# Ideas, 22 December 2026

What a person who saves pages and text every day would be glad of, best first. Read for it: the whole app at 0.3 and the
decisions made so far. There were no gathered complaints: this is judgement from the code, not research. Nothing here
adds a setting, a second menu item, a notification or a request to anyone else's server.

## Drafted

1. **Documents from Finder** (`draft/finder-files`). The same «Save as Markdown» on Word, OpenDocument, RTF and HTML
   files, several at once.
   - Helps: anyone who feeds documents to a model or keeps notes in Markdown; weekly for most, daily at an office.
   - Cost: about 130 lines in the helper and the shared writer. No clutter in the app; one more item in Finder's
     right-click menu, only on these kinds of file.
   - Could go wrong: the system's Word importer drops pictures and may flatten complex lists; headings are guessed by
     size, so a document whose headings are only bold gets none.
2. **Page facts** (`draft/page-facts`). The header of a saved page says who wrote it and when: «By Jane Doe, published
   2026-12-01, updated 2026-12-20».
   - Helps: every reader of the file later, and a model that has to judge how old the text is; on most article saves.
   - Cost: about 45 lines in extract.js, one line in the file, none when the page names nothing.
   - Could go wrong: a page that states a wrong author or date is quoted as it states it.
3. **Code blocks** (`draft/code-blocks`). Lines of code in a selection become one fenced block with its indentation,
   not a row of separate `lines`.
   - Helps: whoever saves from documentation, Xcode or a terminal; each such save.
   - Cost: about 75 lines in the Markdown writer, nothing on screen.
   - Could go wrong: a letter set wholly in a fixed-width font becomes a code block too (today every line of it is
     wrapped in backticks).

## Next five

4. **PDF from Finder.** The same item on a PDF: its text with the broken lines joined back into paragraphs.
   - Helps: weekly, papers and invoices. Builds on 1.
   - Cost: PDFKit and about 100 lines of joining rules; no clutter.
   - Could go wrong: two columns, tables and hyphens; a scan has no text and must say so.
5. **All the selected tabs.** With several tabs selected in Safari, the page item saves each one as its own file.
   - Helps: research with ten open tabs, some weeks daily.
   - Cost: about 20 lines in background.js, no new item.
   - Could go wrong: it hangs on whether Safari tells an extension which tabs are selected, which must be tried on a Mac
     first; tabs that have not loaded; Copy would need the joining from 1.
6. **Text inside frames.** Text a page shows in a frame (documentation viewers, course sites, embedded posts) is saved
   in its place.
   - Helps: seldom, but then the file is otherwise without its main text.
   - Cost: about 50 lines; the script runs in each frame and the parts are put together.
   - Could go wrong: advertising frames; only frames above a sensible size, holding real text, should count.
7. **Where a selection came from.** A selection saved in Safari starts with the page's address, as a page save does.
   - Helps: often, every quoted passage.
   - Cost: one more send type and about 25 lines.
   - Could go wrong: this is why it is not drafted. WebKit hands Services the address the tab first loaded, not the
     current one, so on sites that change pages without loading (YouTube, Google's AI Mode) the address would be of
     another page. A wrong source is worse than none.
8. **The app's own words in the page's language.** «Channel» and «Comments» in a YouTube file follow the page's
   language.
   - Helps: every YouTube save by anyone who reads in another language, and a model that takes its language from the file.
   - Cost: about 15 lines, no clutter.
   - Could go wrong: it needs a short list of languages and one to fall back on.

## Further down

9. **Footnotes as footnotes.** A page's notes become Markdown footnotes in selections too. Wikipedia and essays; 60
    lines; marks are hard to tell from other small links.
10. **Formulas in selections.** A page save keeps formulas; a selection loses them, since rich text carries only a
    picture or loose letters. Rarely; there is no clean official way to get the source.
11. **Table alignment.** Columns of numbers aligned right, as on the page. Looks only; 15 lines.
12. **Text recognised in pictures in Finder.** The same item on a screenshot. Overlaps with the OCR tools people already
    have, so last.
