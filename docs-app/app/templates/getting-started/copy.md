# Copy components

Copy a component's source into your app, so that you can change it.

Most apps install Joinery from npm (see [Installation](/getting-started/installation.md)) and
get every fix with an update. To change a component's markup or behaviour, not only its look,
copy it into your app, as shadcn/ui does. `npx ember-joinery add` writes the component's source
into your app, where you can edit it. Its look still comes from Joinery's CSS, and its harness
still tests it.

<div class="callout">

**New in 1.1.** The `ember-joinery` CLI publishes with Joinery 1.1.

</div>

## Add a component

```bash
npx ember-joinery add dialog
```

```text
Created app/joinery/components/dialog.gts
Created app/joinery/messages.ts
Created app/joinery/components/button.gts
Created app/joinery/components/icon.gts

Installing @ember-joinery/primitives@^1.1.0 lucide@^0.474.0 with pnpm…
```

The command copies the component and every component that it uses (Dialog uses Button and
Icon). It also copies `messages.ts`, their built-in strings, for
[translation](/internationalization/index.md). The copies keep the folder layout of the package,
so their imports of each other work with no change.

Then the command installs the npm packages that the copies import and your app does not have yet.
It uses the package manager that your lockfile names. Name as many components as you like, or
pass `--all`. `npx ember-joinery list` prints them all.

Import a copy from your app by its path:

```gts
import Dialog from 'my-app/joinery/components/dialog.gts'
import Button from 'my-app/joinery/components/button.gts'

<template>
  <Dialog @name="edit-profile" as |d|>
    <Button @variant="outline" {{d.trigger}}>Edit profile</Button>
    <d.Content>…</d.Content>
  </Dialog>
</template>
```

The copies are TypeScript (`.gts`), as Joinery's source is. Thus, your app needs TypeScript and
`@babel/plugin-transform-typescript` in its Babel config. The CLI tells you when your
`package.json` does not list `typescript`. Joinery tests the copies in a Vite (Embroider) app with
TypeScript. Its own test app is the same kind of app.

## What still comes from npm

A copy is the component's own layer. Its dependencies stay in packages:

- **Behaviour**: `@ember-joinery/primitives`, the headless layer (focus, dismissing, the top
  layer, keyboard handling). shadcn's copies keep Radix as a dependency the same way.
- **Icons**: `lucide`.
- **Styles**: Joinery's CSS, from `@ember-joinery/ember` (the CLI tells you when your app
  does not have it). A copy renders the same `jn-*` classes, so keep the
  `tokens.css` and `joinery.css` imports from [Installation](/getting-started/installation.md).
  [Theming](/getting-started/theming.md) and [Styles](/getting-started/styles.md) also apply to
  copies. To restyle one component, add a class or edit its markup.
- **Tests**: `@ember-joinery/test-support`. A copy keeps its `data-test-jn-*` attributes, so
  its harness drives it unchanged (see [Testing](/getting-started/testing.md)):

```gts
import { DialogHarness } from '@ember-joinery/test-support'
import Dialog from 'my-app/joinery/components/dialog.gts'

test('it opens', async function (assert) {
  await render(
    <template>
      <Dialog @name="edit-profile" as |d|>…</Dialog>
    </template>,
  )
  const dialog = new DialogHarness('edit-profile')
  await dialog.open()
  await dialog.read('isOpen').should.be.true()
})
```

## joinery.json

The first `add` writes `joinery.json` at your app's root. The file records where the copies go,
and a hash of each file that the command wrote. With the hashes, a later `add` can tell an
edited copy from an unchanged copy:

```json
{
  "path": "app/joinery",
  "files": {
    "components/button.gts": "3f1c…",
    "components/dialog.gts": "9a0e…"
  }
}
```

Commit it with the copies. Later runs read it, so an update goes to the folder of the first copy. To
put the copies somewhere else, use `--path` on the first run
(`npx ember-joinery add dialog --path app/ui`). After that, `--path` must match the path in the
file, so the copies are never in two places. To move them, move the files and edit `path`.

## Update a component

Your copies do not change when Joinery changes. To update a copy, run `add` again, as with
shadcn. The command updates a copy that you did not touch. It asks before it overwrites a copy
that you edited. Look at the changes first:

1. See which files would change:

   ```bash
   npx ember-joinery add dialog --dry-run
   ```

   The command lists each file as `create`, `update`, `overwrite` or `unchanged`, with the npm
   packages that it would install. An update replaces an earlier version's file that you did not
   touch. An overwrite is for a file that you edited, so `add` asks first. Line endings and a
   missing final newline do not count as changes. Run it with the version you want:
   `npx ember-joinery@latest add dialog --dry-run`. An update that needs newer primitives installs
   them.

2. Compare a changed file with this version's:

   ```bash
   npx ember-joinery add dialog --diff dialog.gts
   ```

   Without a file name, `--diff` shows the first five changed files.

3. Take the new version, or merge it by hand. To replace your files with this version's:

   ```bash
   npx ember-joinery add dialog --overwrite
   ```

   Without `--overwrite`, `add` asks before it replaces each file that you edited. With `--yes`, or
   in CI with no terminal, it keeps your files and lists them. A kept file still counts as edited
   the next time.

## Options

```bash
npx ember-joinery add [components...] [options]
```

| Option          | Short | What it does                                                                |
| --------------- | ----- | --------------------------------------------------------------------------- |
| `--yes`         | `-y`  | Skip the confirmation prompt; keep the files that you changed               |
| `--overwrite`   | `-o`  | Overwrite existing files                                                    |
| `--cwd <cwd>`   | `-c`  | Your app's folder (default: the current folder)                             |
| `--all`         | `-a`  | Add every component                                                         |
| `--path <path>` | `-p`  | Where the copies go (default: `joinery.json`'s path, or `app/joinery`)      |
| `--silent`      | `-s`  | Mute output                                                                 |
| `--dry-run`     |       | Show what would change, and write nothing                                   |
| `--diff [path]` |       | Show diffs: the first five changed files, or the one named. Writes nothing  |
| `--view [path]` |       | Show this version's files: the first five, or the one named. Writes nothing |

They are shadcn's `add` options, with the same names and short forms.

## What you cannot copy yet

- **Add-on packages**: Carousel, Chart, Code Block, Data Table, File Upload, the Rich Text
  Editor, Power Calendar and the masked inputs. Install them from npm. Each page tells you this.
- **Primitives**: `@ember-joinery/primitives` stays a package that copies depend on.
- **Blocks**: copy a block from its page in the guide, with the example's Copy button.
