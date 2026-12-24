/** The name of the sample document. */
export const FILE_NAME = 'release-notes.md'

/** One encoding that the status bar offers. */
export interface Encoding {
  value: string
  label: string
}

export const ENCODINGS: Encoding[] = [
  { value: 'utf-8', label: 'UTF-8' },
  { value: 'utf-16', label: 'UTF-16' },
  { value: 'iso-8859-1', label: 'ISO 8859-1' },
  { value: 'windows-1252', label: 'Windows 1252' },
]

/** The text of the sample document: long enough that the editor scrolls. */
export const TEXT = `# Tidewater 2.4

Released on 14 June. This version makes search faster and adds exports.

## New

- Search shows results while you type. A workspace of 40,000 notes
  gives its first results in less than 80 ms.
- You can export a folder as one archive. The archive keeps the
  folder structure and each attachment.
- The editor has a focus mode. It hides the sidebar and the toolbar
  until you move the pointer.
- Tables have a column menu: sort, insert, delete and align.

## Changed

- The sync status is now in the status bar, not in a dialog.
- The default font size is 15 px. Change it in Settings > Editor.
- A pasted link gets the title of its page as its text.
- The app keeps 30 days of history for each note. It kept 7 before.

## Fixed

- A note with more than 500 links opened slowly.
- The caret went to the start of the line after an undo.
- Images from the clipboard lost their transparency.
- The word count did not include the text of footnotes.
- A shared note showed the wrong author after a merge.
- The app did not restore the scroll position of a pinned note.

## Known problems

- Export to PDF does not include the comments in the margin.
- On a slow connection, the first sync of a large workspace can
  take more than ten minutes.

## Thanks

Thank you to the 214 people who tested the beta, and to the
translators of the Dutch, Polish and Korean versions.
`
