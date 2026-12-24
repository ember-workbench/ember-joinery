# Navigation Bar

The bar at the top of a phone screen. It has a back button, a title in the centre, and actions.

shadcn/ui has no navigation bar: this is Joinery's own, with the iOS navigation bar as its
model. It uses Joinery's theme tokens and lucide icons. It is a part for application shells,
together with [Navigation Stack](/components/navigation-stack.md).

<Example @name="navigation-bar-demo" @title="Navigation Bar" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add navigation-bar
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { NavigationBar, NavigationBarLargeTitle } from '@ember-joinery/ember'
```

## Usage

```gts
<NavigationBar as |bar|>
  <bar.Leading><stack.BackButton /></bar.Leading>
  <bar.Title>Ada Lovelace</bar.Title>
  <bar.Trailing><Button @variant="ghost" @size="sm">Edit</Button></bar.Trailing>
</NavigationBar>
```

The bar is a `<header>`, 2.75rem tall. It is sticky at the top of the element that scrolls. This is
the page, or an app shell's `Main` in fullscreen mode. It is a material (`jn-material`, the `bar`
surface), so it becomes glass where the app sets `data-jn-material="glass"`. It keeps clear of the
top and side safe areas (`--jn-safe-top`, `--jn-safe-left`, `--jn-safe-right`).

Render each part one time at most. The title stays in the centre while it fits; a long title
truncates.

## Large title

Set `@largeTitle={{true}}` on the bar. Render `NavigationBarLargeTitle` as the first thing in the
content that scrolls. Give it the same text as the bar's `Title`. The large title is a named export,
not a yielded part, because it renders outside the bar's `<header>`.

```gts
<NavigationBar @largeTitle={{true}} as |bar|>
  <bar.Title>Contacts</bar.Title>
</NavigationBar>
<NavigationBarLargeTitle>Contacts</NavigationBarLargeTitle>
<ul>…</ul>
```

Where the browser has CSS scroll-driven animations, the bar starts clear. Its title, its fill
and its edge show as the large title scrolls under it. When the browser lacks them, or the user
asked for reduced motion, the bar always shows its title. The large title then scrolls away with the
content.

<Example @name="navigation-bar-large-title" @title="Large title" @block={{true}} />

## Actions

`Leading` and `Trailing` take any controls. `@scrollEdge` sets what the bar draws where content
scrolls under it. It is `soft` (a fade, the default), `hard` (a line) or `none`.

<Example @name="navigation-bar-actions" @title="Actions" />

## RTL

Inside an element with `dir="rtl"`, the bar lays out from right to left (see
[Direction](/primitives/direction.md)). `Leading` is on the right.

## API Reference

| Argument      | Type                         | Default | What it does                                               |
| ------------- | ---------------------------- | ------- | ---------------------------------------------------------- |
| `@largeTitle` | `boolean`                    | `false` | Whether the screen has a `NavigationBarLargeTitle`         |
| `@scrollEdge` | `"soft" \| "hard" \| "none"` | `soft`  | What it draws where content scrolls under it               |
| `@name`       | `string`                     |         | Its name, for `NavigationBarHarness` (`data-test-jn-name`) |

It yields its parts, and takes attributes on its `<header>`.

| Part                      | Element           | What it is                                                        |
| ------------------------- | ----------------- | ----------------------------------------------------------------- |
| `Leading`                 | `<div>`           | The start of the bar: the back button                             |
| `Title`                   | `<h1>`, or `@as`  | The title, in the centre                                          |
| `Trailing`                | `<div>`           | The end of the bar: the actions                                   |
| `NavigationBarLargeTitle` | `<div>`, or `@as` | The large title, a named export, hidden from assistive technology |

### Data attributes

| Part        | Attribute           | Value                                         |
| ----------- | ------------------- | --------------------------------------------- |
| root        | `class`             | `jn-navigation-bar jn-material`               |
| root        | `data-slot`         | `navigation-bar`                              |
| root        | `data-material`     | `bar`                                         |
| root        | `data-scroll-edge`  | its `@scrollEdge`; absent for `none`          |
| root        | `data-large-title`  | present with `@largeTitle`                    |
| root        | `data-test-jn`      | `navigation-bar`                              |
| leading     | `class`             | `jn-navigation-bar-leading`                   |
| title       | `class`             | `jn-navigation-bar-title`                     |
| trailing    | `class`             | `jn-navigation-bar-trailing`                  |
| large title | `class`             | `jn-navigation-bar-large-title`               |
| each part   | `data-slot`         | `navigation-bar-` and the part's name         |
| each part   | `data-test-jn-part` | `leading`, `title`, `trailing`, `large-title` |

### CSS variables

| Variable                            | What it is                                                      |
| ----------------------------------- | --------------------------------------------------------------- |
| `--jn-safe-top`                     | The room the bar keeps at the top, above its 2.75rem            |
| `--jn-safe-left`, `--jn-safe-right` | The room the bar and the large title keep at the sides          |
| `--jn-material-color`               | The bar's fill. Set this, not `background`                      |
| `--jn-navigation-bar-reveal`        | How much of the bar shows over a large title, 0 to 1. Read only |

## Keyboard interactions

The bar has no keys of its own. `Tab` moves through its controls in order: leading, then
trailing.

## Accessibility

- The bar is a `<header>`. At the top level of the page, it is the banner landmark. Inside `<main>`,
  an `<article>` or a `<section>`, it is not a landmark.
- `Title` is an `<h1>`. Use `@as` where the screen is not the page's main heading.
- The large title is a visual copy with `aria-hidden="true"`. So the screen has one heading for
  assistive technology.
- A button with only an icon needs an `aria-label`.

## Testing

`NavigationBarHarness` from `@ember-joinery/test-support` drives a bar:

```ts
import { ButtonHarness, NavigationBarHarness } from '@ember-joinery/test-support'

const bar = new NavigationBarHarness('contacts') // <NavigationBar @name="contacts">
await bar.read('title').should.equal('Contacts')
await bar.read('hasLargeTitle').should.be.true()
await bar.find(ButtonHarness, 'add').click()
```

| Member              | What it is                                                     |
| ------------------- | -------------------------------------------------------------- |
| `title`             | The title's text, or `''`                                      |
| `titleElement`      | The title's element, or `null`                                 |
| `leading`           | The start of the bar, or `null`                                |
| `trailing`          | The end of the bar, or `null`                                  |
| `hasLargeTitle`     | Whether the bar has `@largeTitle`                              |
| `largeTitle`        | The large title's text, or `''`                                |
| `largeTitleElement` | The first large title after the bar in the document, or `null` |
| `isSticky`          | Whether the bar stays at the top while the content scrolls     |
