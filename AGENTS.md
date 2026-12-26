# AGENTS.md — Save as Markdown (windowed edition)

Save as Markdown puts «Save as Markdown» into the right-click menu: in Safari (a Safari Web Extension) it saves the page, a YouTube video with its transcript included; on selected text in any app (a Services item) it saves the selection; on documents in Finder (the same item: docx, doc, odt, rtf, rtfd, html) it saves their text; each as «YYYY-MM-DD HH-MM-SS Title.md». This edition has one small settings window. The CLI edition (geragarazagh/save-as-markdown-cli) is a copy of this source with the window cut out and every setting a command; a fix in the function code (the extension's Resources and handler, the Services helper, `Shared/MarkdownFile.swift`) goes into both repos.

## Architecture

- `app/Save as Markdown/Save as Markdown/AppDelegate.swift` — the app: the settings window built in code (icon, name, version, Check for Updates…, Save To, Copy, Safari Extension, links, Quit). Closing the window quits the app; on every launch it registers the Services helper with Launch Services.
- `Updates.swift` — Sparkle 2, checking while the app runs (the window is open), at most once a day, never after a save.
- `Shared/MarkdownFile.swift` — settings in the app group `4PWXU4KC48.com.geragaraza.SaveAsMarkdown` and the one writer (no overwrite, file names sanitised).
- `Save as Markdown Extension/` — the Safari Web Extension: `extract.js` (page to Markdown with its author and dates in the header, YouTube transcripts), `defuddle.js` (vendored, pinned by sha256 in `build`), `background.js`; the native handler calls `MarkdownFile.deliver`.
- `selection.js` (the extension, on every page) and `Shared/PageSource.swift` — a selection saved in Safari begins with its page’s title and address, as a page does: the right click hands them to the app group (one record, gone once used or after two minutes), the helper takes them when the text’s first or last forty letters agree. No record, no address: WebKit’s own web archive names the address the page was first loaded from.
- `Save as Markdown Service/` — the windowless Services helper (`SaveService.swift`: HTML scrubbed of every fetching reference before import), built by `./build` with swiftc.

## Build

- `./build` — Developer ID signed app in `out/` (Xcode for the app and appex, swiftc for the helper, Sparkle from `vendor/` with a pinned checksum). `./build install` — notarised, stapled, installed, the extension and the helper registered.
- Release: `~/.local/share/signing/release .` (notarised app, `SaveAsMarkdown.dmg`, `appcast.xml` served as `releases/latest/download/appcast.xml`).

## Invariants

- Nothing runs in the background: Safari runs the extension, macOS starts the helper for a save, the app runs only while its window is open. No login item.
- Same bundle ids as the CLI edition (`com.geragaraza.SaveAsMarkdown`, `.Extension`, `.Service`): one of the two is installed at a time (cask `conflicts_with`), settings and Safari's permission carry over.
- One registered copy: Launch Services and pluginkit must know only the installed bundle; two copies give Safari two extensions.
- The extension asks for all websites and the helper may write anywhere under the home folder and /Volumes: the saved folder is the user's choice.
