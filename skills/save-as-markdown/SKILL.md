---
name: save-as-markdown
description: "Installs and explains Save as Markdown for Mac, windowed edition: «Save as Markdown» in the right-click menu saves a Safari page (YouTube with its transcript), text selected in any app, or documents picked in Finder (docx, doc, odt, rtf, rtfd, html) as a .md file; where files go and what is copied are set in its small window. Use when installing it, checking why a save did not appear, or choosing between the windowed and the CLI edition."
license: MIT
compatibility: "Apple silicon Mac, macOS 13+."
---

# Save as Markdown

A right-click saves the Safari page as Markdown (YouTube: the video's transcript included), or the selected text of any app through the Services menu, into a file «YYYY-MM-DD HH-MM-SS Title.md». Title is the page's title in Safari, the selection's first line elsewhere. The same item on documents in Finder (docx, doc, odt, rtf, rtfd, html; several at once too) saves their text, each under the document's name, with headings and list numbers from Word and OpenDocument files (rtf and rtfd: list numbers, headings only as far as their size shows them; doc: the same of headings, and its list numbers are lost, so save it as docx first; footnotes and equations are not kept); the documents stay as they are.

## Install

```sh
brew install geragarazagh/tap/save-as-markdown
```

Open the app once (it registers the Services item), then the user ticks the extension in Safari > Settings > Extensions and allows websites (Safari's rule: no command can do it). The app's window has a button that opens that page.

## Settings

All in the app's window: Save To (Desktop, Downloads, Documents, a chosen folder, or none: the Markdown is only copied), Copy (nothing, the Markdown, the file's path, or the file itself), a button to Safari's settings, Check for Updates. At first: Desktop, nothing copied. A chosen folder must lie under the home folder or /Volumes. Closing the window quits the app; nothing runs in the background.

To set it from a terminal, or for an agent, use the CLI edition instead (`brew install geragarazagh/tap/save-as-markdown-cli`, skill `save-as-markdown-cli`): the same app with no window, same settings. Only one edition is installed at a time.

## When a save does not appear

- Safari: the extension is off or not allowed on the site (Safari > Settings > Extensions, then Websites).
- Other apps: the item may sit under Services in the right-click menu when many services are on; text must be selected, or in Finder a document of those kinds.
- The file goes to the Save To folder; with «none» only the clipboard gets the Markdown.

## Customizing & rebuilding from source

Clone `https://github.com/geragarazagh/save-as-markdown`, read `AGENTS.md`, run `./build` (full Xcode with Icon Composer; the signing identity in `build`, the team in the Xcode project and the team prefix of the app group are the author's: put your own there, the extension and the app group need Developer ID signing).
