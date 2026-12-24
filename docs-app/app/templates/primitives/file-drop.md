# File Drop

A zone to drop files on, or to click to pick them, as ember-primitives' FileDrop. A way to take
files that the user drops anywhere on the page, as ember-primitives' DocumentFileDrop. They have
no styles. The styled [File Drop](/components/file-drop.md) uses them.

<Example @name="file-drop-headless" @title="A drop zone of your own" />

## Usage

```gts
import { DocumentFileDrop, FileDrop } from '@ember-joinery/primitives/file-drop'

<template>
  <FileDrop @accept="video/*" @onFiles={{this.load}} as |zone|>
    {{if zone.isDragging "Let go to add it" "Drop a video here, or click to choose one"}}
  </FileDrop>

  <DocumentFileDrop @accept="video/*" @onFiles={{this.load}} as |page|>
    {{#if page.isDragging}}<div class="overlay">Drop to load</div>{{/if}}
  </DocumentFileDrop>
</template>
```

- `FileDrop` is a `<label>` for a visually hidden `<input type="file">`. It has `data-dragging`
  while the user drags files over it. Show its focus with `:focus-within`, because the focused
  input is hidden.
- `@accept` filters drops as the file picker does: extensions (`.mkv`), wildcards (`video/*`)
  and exact types. Without `@multiple`, it takes only the first file that matches.
- `isDragging` does not flicker as the pointer crosses children. A drag of text or links is not
  a file drag.
- `DocumentFileDrop` renders nothing of its own. It stops a dropped file from opening in the
  tab. It leaves a drop on a `FileDrop` to that `FileDrop`.

## Drop anywhere on the page

Drag a file over any part of this page. Then drop it anywhere. `DocumentFileDrop` renders only
its block, which gets `page.isDragging`. Here, a paragraph in the block shows it with
`data-dragging`.

<Example @name="file-drop-document-headless" @title="Drop anywhere on the page" />

## API

`FileDrop` takes `@onFiles`, `@accept`, `@multiple`, `@disabled` and `@name`. `DocumentFileDrop`
takes `@onFiles`, `@accept` and `@multiple`. Both yield `{ isDragging }`. For a drop target of
your own, the module exports `accepts(file, accept)`, `filesFrom(files, accept, multiple)`,
`hasFiles(event)` and `DragState`.

## Keyboard interactions

| Key     | What it does                                         |
| ------- | ---------------------------------------------------- |
| `Tab`   | Moves focus to the zone's file input                 |
| `Enter` | Opens the file picker (the browser's, for the input) |
| `Space` | Opens the file picker                                |

Drag and drop has no keyboard equivalent. Thus the file picker is always there as a way to pick
files. `DocumentFileDrop` takes only drops, so also give the page a `FileDrop` (or a file
input).

## Accessibility

- `FileDrop` is a `<label>` for a visually hidden `<input type="file">`. The input stays in the
  tab order. The text in the zone is its accessible name. Write it as an instruction ("Drop
  images here, or click to choose").
- Show focus on the zone with `:focus-within`, because the focused input is hidden.
- `@disabled` disables the input, so the zone leaves the tab order.
- `DocumentFileDrop` renders no element and takes no focus. Its block shows content during a
  drag for sighted users only. The caller must announce the files that it takes.

## Testing

```ts
import { FileDropHarness, dropFiles } from '@ember-joinery/test-support'

await new FileDropHarness().drop([file]) // a FileDrop
await dropFiles(document.body, [file]) // a DocumentFileDrop
```

The [File Drop](/components/file-drop.md#testing) page lists their members.

## Upstream

ember-primitives' [File Drop](https://github.com/universal-ember/ember-primitives/blob/9584c783bae34e6f0b628ec09a1e1f3cbdb4107e/ember-primitives/src/components/file-drop.gts) at
universal-ember/ember-primitives@9584c78 (0.64.2). Joinery adds `@disabled`.
