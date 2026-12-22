// Save as Markdown's app: the one small settings window of his apps' family (dev/apps.md, «The small fixed window»;
// ~/.local/share/holdq/window.swift), built in code: icon, name, version, Save To, Copy, Safari Extension, links, Quit.
// Nothing of this app runs in the background (Safari runs the extension, the system starts the Services helper), so
// closing the window quits it, and the family's Open at Login is not shown: nothing to start at login, and a control
// that does nothing is not shown. On every launch it also registers its
// windowless helper (Contents/Library/Services), since Launch Services does not look inside an app bundle for a
// Services provider by itself (registerHelper). The owner's layout «variant 1», 2026-11-29. Opus 5.5, 2026-11-29.
// Since 0.1 (same day) Check for Updates… is back: Sparkle checks while the app runs, i.e. when the window is opened,
// at most once a day, and never after a save (his word: a window after a save «будет мешать»).
import Cocoa
import SafariServices

let extensionBundleIdentifier = "com.geragaraza.SaveAsMarkdown.Extension"

@main
enum Main {
    // Written out because @main on an NSApplicationDelegate without a main storyboard never sets the delegate.
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: SettingsWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        registerHelper()
        NSApp.mainMenu = mainMenu()
        _ = Updates.shared   // the check, when a day has passed since the last one
        window = SettingsWindow()
        window?.show()
    }

    /// The helper becomes a Services provider once Launch Services knows it, and Launch Services learns of a bundle when
    /// it is launched. LSRegisterURL would be the direct way, but in the sandbox it fails (-10819, measured 2026-11-29
    /// on a fresh macOS 27.2 user: no «Save as Markdown» in Services after the first launch; on the owner's Mac `build
    /// install` had run lsregister by hand, which hid it). So the helper is launched, told by the shared store that the
    /// launch is only for this (a sandboxed app's launch arguments are dropped: measured, the helper got none), quits
    /// at once, and Services are refreshed. Not from App Translocation (a quarantined app opened where it was not moved by
    /// Finder): that path is a temporary mount, and a provider registered there is gone with it.
    func registerHelper() {
        let app = Bundle.main.bundleURL
        guard !app.path.contains("/AppTranslocation/") else { return }
        let helper = app.appendingPathComponent("Contents/Library/Services/Save as Markdown Service.app")
        let c = NSWorkspace.OpenConfiguration()
        c.activates = false
        c.addsToRecentItems = false
        Settings.store.set(Date(), forKey: Settings.registerKey)
        NSWorkspace.shared.openApplication(at: helper, configuration: c) { _, _ in
            DispatchQueue.main.async { NSUpdateDynamicServices() }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    /// The smallest menu a windowed app needs: About and Quit, and Close Window for ⌘W.
    func mainMenu() -> NSMenu {
        let name = "Save as Markdown"
        let bar = NSMenu()
        let appItem = NSMenuItem(), appMenu = NSMenu()
        appMenu.addItem(withTitle: "About \(name)", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        let check = appMenu.addItem(withTitle: "Check for Updates…", action: #selector(Updates.check), keyEquivalent: "")
        check.target = Updates.shared
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit \(name)", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        bar.addItem(appItem)
        let fileItem = NSMenuItem(), fileMenu = NSMenu(title: "File")
        fileMenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        fileItem.submenu = fileMenu
        bar.addItem(fileItem)
        return bar
    }
}

// The app's own icon, as Finder shows it now: on macOS 26+ the icon follows the theme (Assets.car), so it is fetched
// again whenever the window's appearance changes; NSApp.applicationIconImage keeps the one from launch. (Copied from
// the family's window.swift.)
final class AppIconView: NSImageView {
    override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); refresh() }
    override func viewDidChangeEffectiveAppearance() { super.viewDidChangeEffectiveAppearance(); refresh() }
    // NSWorkspace gives the icon at 32 pt and an image view never enlarges it by itself (seen at a third of the frame).
    private func refresh() {
        let icon = NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)
        icon.size = bounds.size
        imageScaling = .scaleProportionallyUpOrDown
        image = icon
    }
}

final class SettingsWindow: NSObject, NSWindowDelegate {
    let window: NSWindow
    let saveTo = NSPopUpButton(frame: .zero, pullsDown: false)
    let copy = NSPopUpButton(frame: .zero, pullsDown: false)
    var extensionLabel: NSTextField?
    private var keyMonitor: Any?
    // Screenshots of the window are taken off the person's screen (his rule: nothing appears on it unannounced):
    // `-hidden YES` shows it under the desktop picture and leaves the active app alone: screencapture -l still reads it,
    // the person sees nothing. Not a setting anyone sees. Why not off screen: macOS 27 does not composite a window
    // placed off every screen, so neither screencapture nor ScreenCaptureKit can read it (measured 2026-11-29).
    private let hidden = UserDefaults.standard.bool(forKey: "hidden")

    // The family's numbers (window.swift): 340 pt wide, 20 pt margins, rows 34 pt apart with the lowest label at 59,
    // links at 20 and Quit at 16, Check for Updates… 37 pt above the top row's label and 32 pt under the version, name
    // 16 pt above the version, icon 26 pt above the name and 26 pt under the title bar (HoldQ's window.swift).
    static let W: CGFloat = 340, M: CGFloat = 20, pitch: CGFloat = 34, firstRow: CGFloat = 59
    static let rows = 3
    static var topRow: CGFloat { firstRow + pitch * CGFloat(rows - 1) }          // 127
    static var updatesY: CGFloat { topRow + 37 }                                  // 164
    static var versionY: CGFloat { updatesY + 32 }                                // 196
    static var height: CGFloat { versionY + 16 + 26 + 64 + 26 }                   // 328

    override init() {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: Self.W, height: Self.height),
                          styleMask: [.titled, .closable], backing: .buffered, defer: false)
        super.init()
        build()
        refresh()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self, e.window === self.window else { return e }
            let f = e.modifierFlags.intersection([.command, .option, .control, .shift])
            if e.keyCode == 53 && f.isEmpty || e.charactersIgnoringModifiers == "w" && f == .command { self.window.performClose(nil); return nil }
            return e
        }
    }

    func build() {
        window.title = "Save as Markdown"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.standardWindowButton(.miniaturizeButton)?.isHidden = true
        window.standardWindowButton(.zoomButton)?.isHidden = true
        let v = window.contentView!
        let W = Self.W, M = Self.M

        @discardableResult func text(_ s: String, _ font: NSFont, _ color: NSColor, _ frame: NSRect, _ align: NSTextAlignment) -> NSTextField {
            let l = NSTextField(labelWithString: s)
            l.font = font; l.textColor = color; l.alignment = align; l.frame = frame
            v.addSubview(l)
            return l
        }
        let vy = Self.versionY
        v.addSubview(AppIconView(frame: NSRect(x: (W - 64) / 2, y: vy + 16 + 26, width: 64, height: 64)))
        text("Save as Markdown", .boldSystemFont(ofSize: 15), .labelColor, NSRect(x: M, y: vy + 16, width: W - 2 * M, height: 20), .center)
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        text(version, .systemFont(ofSize: 11), .secondaryLabelColor, NSRect(x: M, y: vy, width: W - 2 * M, height: 14), .center)
        let updates = NSButton(title: "Check for Updates…", target: Updates.shared, action: #selector(Updates.check))
        updates.bezelStyle = .rounded
        updates.controlSize = .small
        updates.font = .systemFont(ofSize: 11)
        updates.refusesFirstResponder = true
        updates.sizeToFit()
        updates.frame.origin = NSPoint(x: (W - updates.frame.width) / 2, y: Self.updatesY)
        v.addSubview(updates)

        // A row: the label left at 13 pt, its small control right, both centred on the label's line.
        @discardableResult func row(_ index: Int, _ label: String, _ control: NSControl) -> NSTextField {
            let y = Self.topRow - Self.pitch * CGFloat(index)
            let l = text(label, .systemFont(ofSize: 13), .labelColor, NSRect(x: M, y: y, width: 150, height: 18), .left)
            if control is NSPopUpButton { control.setAccessibilityTitleUIElement(l) }   // VoiceOver: «Copy», not the popup's value alone
            control.controlSize = .small
            control.font = .systemFont(ofSize: 11)
            control.refusesFirstResponder = true
            v.addSubview(control)
            place(control, y: y)
            return l
        }
        saveTo.autoenablesItems = false
        saveTo.target = self; saveTo.action = #selector(saveToChanged)
        copy.autoenablesItems = false
        copy.target = self; copy.action = #selector(copyChanged)
        for (title, value) in [("Nothing", "none"), ("Markdown", "markdown"), ("File Path", "path"), ("File", "file")] {
            copy.addItem(withTitle: title); copy.lastItem?.representedObject = value
        }
        let safari = NSButton(title: "Safari Settings…", target: self, action: #selector(openSafariSettings))
        safari.bezelStyle = .rounded
        row(0, "Save To", saveTo)
        row(1, "Copy", copy)
        extensionLabel = row(2, "Safari Extension", safari)

        var x = M
        for (label, url) in [("Herman Harazha", "https://geragaraza.com"), ("GitHub", "https://github.com/geragarazagh/save-as-markdown")] {
            let b = NSButton(title: label, target: self, action: #selector(openLink(_:)))
            b.isBordered = false
            b.attributedTitle = NSAttributedString(string: label, attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.linkColor])
            b.toolTip = url
            b.refusesFirstResponder = true
            b.sizeToFit()
            b.frame.origin = NSPoint(x: x, y: 20)
            v.addSubview(b)
            x += b.frame.width + 12
        }
        let quit = NSButton(title: "Quit", target: NSApp, action: #selector(NSApplication.terminate(_:)))
        quit.bezelStyle = .rounded
        quit.controlSize = .small
        quit.font = .systemFont(ofSize: 11)
        quit.refusesFirstResponder = true
        quit.sizeToFit()
        quit.frame.origin = NSPoint(x: W - M - quit.frame.width, y: 16)
        v.addSubview(quit)
    }

    /// Sized to its content, right edge on the margin, centred on the row label's line (label y + 9).
    func place(_ c: NSControl, y: CGFloat) {
        c.sizeToFit()
        // A long custom folder name would run into the label: the popup stops at 170 pt and truncates the title.
        if c.frame.width > 170 { c.frame.size.width = 170 }
        c.frame.origin = NSPoint(x: Self.W - Self.M - c.frame.width, y: (y + 9 - c.frame.height / 2).rounded())
    }

    func show() {
        if hidden {
            window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) - 1)
            window.center()
            window.orderFrontRegardless()
            return
        }
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        Updates.shared.appOpened()
    }

    // MARK: settings

    /// The popups drawn again from the stored settings, so the window always shows what a save will do.
    func refresh() {
        saveTo.removeAllItems()
        func add(_ title: String, _ value: String, icon: NSImage? = nil) {
            saveTo.addItem(withTitle: title)
            saveTo.lastItem?.representedObject = value
            saveTo.lastItem?.image = icon
        }
        add("Desktop", "desktop"); add("Downloads", "downloads"); add("Documents", "documents")
        saveTo.menu?.addItem(.separator())
        let current = Settings.saveTo
        let custom = !["desktop", "downloads", "documents", "none"].contains(current)
        if custom {
            let icon = NSWorkspace.shared.icon(forFile: current)
            icon.size = NSSize(width: 16, height: 16)
            add(FileManager.default.displayName(atPath: current), current, icon: icon)
            saveTo.lastItem?.toolTip = current
        }
        add("Other…", "other")
        saveTo.menu?.addItem(.separator())
        add("Don’t Save", "none")
        saveTo.selectItem(at: saveTo.indexOfItem(withRepresentedObject: current))

        // Don’t Save leaves the Markdown on the clipboard as the only result; File Path and File need a file.
        let noFile = current == "none"
        for item in copy.itemArray {
            let v = item.representedObject as? String
            item.isEnabled = !(noFile && (v == "none" || v == "path" || v == "file"))
        }
        copy.selectItem(at: copy.indexOfItem(withRepresentedObject: Settings.effectiveCopy))
        place(saveTo, y: Self.topRow)
        place(copy, y: Self.topRow - Self.pitch)
    }

    /// An extension that is off is why nothing happens in Safari, and only Safari's settings turn it on: said the way Fully
    /// says it of macOS's double-click. Asked each time the window comes to the front, since the switch is flipped elsewhere.
    func refreshExtension() {
        SFSafariExtensionManager.getStateOfSafariExtension(withIdentifier: extensionBundleIdentifier) { @Sendable [weak self] state, _ in
            let on = state?.isEnabled   // answered off the main thread
            DispatchQueue.main.async {
                guard let label = self?.extensionLabel, let on else { return }   // unknown: nothing is claimed
                label.stringValue = on ? "Safari Extension" : "Safari Extension: Off"
                label.textColor = on ? .labelColor : .systemRed
            }
        }
    }

    func windowDidBecomeKey(_ notification: Notification) { refreshExtension() }

    @objc func saveToChanged() {
        guard let value = saveTo.selectedItem?.representedObject as? String else { return }
        if value == "other" { chooseFolder(); return }
        Settings.saveTo = value
        // Copy is not touched: effectiveCopy gives the Markdown while there is no file, and the person's choice is back
        // with the file (it was overwritten for good until 2026-12-22).
        refresh()
    }

    @objc func copyChanged() {
        if let value = copy.selectedItem?.representedObject as? String { Settings.copy = value }
        refresh()
    }

    func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Choose"
        panel.directoryURL = URL(fileURLWithPath: Settings.folder(Settings.saveTo) ?? Settings.home + "/Desktop")
        panel.beginSheetModal(for: window) { [weak self] response in
            guard let self else { return }
            defer { self.refresh() }   // a cancel puts the popup back on the current folder
            guard response == .OK, let url = panel.url else { return }
            let path = url.standardizedFileURL.path
            guard Settings.reachable(path) else {
                // The appex and the helper may write only under the home and /Volumes; a folder elsewhere would fail
                // every save, so it is refused here, as a fact.
                let a = NSAlert()
                a.messageText = "This folder can’t be used."
                a.informativeText = "“\(path)” is outside your home folder and outside /Volumes. Save as Markdown can save only there."
                a.beginSheetModal(for: self.window)
                return
            }
            Settings.saveTo = path
        }
    }

    @objc func openSafariSettings() {
        SFSafariApplication.showPreferencesForExtension(withIdentifier: extensionBundleIdentifier) { error in
            guard let error else { return }
            DispatchQueue.main.async {
                let a = NSAlert()
                a.messageText = "Safari Settings didn’t open."
                a.informativeText = error.localizedDescription
                a.runModal()
            }
        }
    }

    @objc func openLink(_ b: NSButton) {
        if let s = b.toolTip, let u = URL(string: s) { NSWorkspace.shared.open(u) }
    }
}
