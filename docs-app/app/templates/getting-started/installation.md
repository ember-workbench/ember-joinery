# Installation

How to install and set up Joinery in your app.

Joinery works with Ember 6.12 LTS and 7. It works in Vite (Embroider) apps and classic ember-cli
apps, with or without Tailwind. Its packages are v2 addons: import what you use into `.gjs` and
`.gts` files. Each kind of app has an example in the repository's
[`examples/`](https://github.com/ember-workbench/ember-joinery/tree/main/examples) folder. CI builds
and tests each example.

<div class="callout">

**Not on npm yet.** Joinery publishes after the review of its first release. Until then, these
are the steps the example apps follow inside the repository.

</div>

To change a component's source, copy it into your app with `npx ember-joinery add`, instead of
installing it. See [Copy components](/getting-started/copy.md). The steps below still apply, because
copies use Joinery's CSS and harnesses.

## Vite apps

Add the packages:

```bash
pnpm add @ember-joinery/ember
pnpm add --save-dev @ember-joinery/test-support
```

Then import Joinery's CSS once, in `app/app.ts`: the theme's tokens, then the components:

```ts
import '@ember-joinery/ember/tokens.css'
import '@ember-joinery/ember/joinery.css'
```

The rules sit in the `joinery` cascade layer, so your own CSS always wins over them.
[Theming](/getting-started/theming.md) has the other base colours.
[Styles](/getting-started/styles.md) has the other seven styles. The
[Theme Builder](/getting-started/theme-builder.md) makes a theme of your own.

The examples import icons from [`lucide`](https://lucide.dev/), as shadcn's do, one at a time:

```bash
pnpm add lucide
```

Now use a component:

```gts
import { Button, Icon } from '@ember-joinery/ember'
import { ArrowUpRight } from 'lucide'

<template>
  <Button @variant="outline">
    Open
    <Icon @icon={{ArrowUpRight}} data-icon="inline-end" />
  </Button>
</template>
```

## Classic apps

Classic ember-cli apps use v2 addons through
[ember-auto-import](https://github.com/embroider-build/ember-auto-import), version 2 or later.
They also need
[ember-template-imports](https://github.com/ember-template-imports/ember-template-imports) for
`.gjs` and `.gts` files:

```bash
pnpm add --save-dev ember-auto-import ember-template-imports @ember-joinery/ember @ember-joinery/test-support
```

Import the CSS (`tokens.css`, then `joinery.css`) from `app/app.js` as in a Vite app.
ember-auto-import bundles it, along with the components you import into your `.gjs` and `.gts`
files.

## Tailwind apps

Joinery does not need Tailwind, but it works with Tailwind. Import `tokens.css` and
`joinery.css` as above. At the start of your Tailwind entry point, put Joinery's layer between
Tailwind's `base` and `components`. Then import Joinery's `tailwind.css`. It maps the tokens to
Tailwind's theme (`bg-primary`, `rounded-lg`) and adds the `dark:` variant:

```css
/* Layers declared first lose. */
@layer theme, base, joinery, components, utilities;
@import 'tailwindcss';
@import '@ember-joinery/ember/tailwind.css';
```

Tailwind's preflight is in `base`. It resets every button, input and margin. With Joinery's
layer above it, those resets do not undo Joinery's padding, borders and backgrounds. With
Tailwind's utilities above Joinery's layer, a `class="…"` on a component overrides its own
styles. The `@layer` line must come before any other style sheet declares a layer. Thus, import
this entry point before `joinery.css`.

## The opt-in add-ons

Components that use a heavy library are packages of their own. An app that does not use them
never installs the library. Each takes `@ember-joinery/ember` as a peer, and has its harnesses at
its own `/test-support`:

| Package                         | What it adds                                                         | Install                                                      |
| ------------------------------- | -------------------------------------------------------------------- | ------------------------------------------------------------ |
| `@ember-joinery/chart`          | [Charts](/components/chart.md), on d3                                | `pnpm add @ember-joinery/chart`                              |
| `@ember-joinery/carousel`       | [Carousel](/components/carousel.md), on Embla                        | `pnpm add @ember-joinery/carousel`                           |
| `@ember-joinery/data-table`     | [Data Table](/components/data-table.md), on TanStack Table           | `pnpm add @ember-joinery/data-table`                         |
| `@ember-joinery/code-block`     | [Code Block](/components/code-block.md), on Shiki                    | `pnpm add @ember-joinery/code-block`                         |
| `@ember-joinery/file-upload`    | [File Upload](/components/file-upload.md), on ember-file-upload      | `pnpm add @ember-joinery/file-upload tracked-built-ins`      |
| `@ember-joinery/tiptap`         | [Rich Text Editor](/components/rich-text-editor.md), on Tiptap       | `pnpm add @ember-joinery/tiptap @tiptap/core @tiptap/pm`     |
| `@ember-joinery/power-calendar` | [Power Calendar](/components/power-calendar.md) and its date pickers | `pnpm add @ember-joinery/power-calendar ember-concurrency`   |
| `@ember-joinery/maskito`        | [Masked Input](/components/masked-input.md) and Phone Input          | `pnpm add @ember-joinery/maskito`                            |
| `@ember-joinery/formwright`     | Joinery's inputs as [Formwright](/formwright/index.md) controls      | `pnpm add @ember-joinery/formwright @ember-formwright/ember` |
| `@ember-joinery/auth`           | [Sign-in](/auth/index.md) with each provider, and its screens        | `pnpm add @ember-joinery/auth`                               |
| `@ember-joinery/scene`          | [Scene](/components/scene.md), a 3D view on Three.js                 | `pnpm add @ember-joinery/scene three`                        |

Their CSS is in `joinery.css` already, so you import nothing more.

## TypeScript and Glint

The packages ship their type declarations. Every component has a Glint signature. Glint checks
its arguments, blocks and element in your `.gts` templates, with no registry to add. The
[API reference](/reference/index.md) lists the types of each package.

## Testing

`@ember-joinery/test-support` has a harness for every component. Write your tests with the
harnesses. End each test with an axe audit. See [Testing](/getting-started/testing.md).
