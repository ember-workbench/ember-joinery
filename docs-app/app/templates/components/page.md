# Page

One screen of an app: a header with a title, a description and actions, over a body.

shadcn/ui has no Page. Joinery's Page is its own component, based on Saas UI's `Page`. It goes in
an [App Shell](/components/app-shell.md)'s `Main`.

<Example @name="page-demo" @title="Page" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add page
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Page } from '@ember-joinery/ember'
```

## Usage

```gts
<Page as |page|>
  <page.Header>
    <page.Title>Contacts</page.Title>
    <page.Description>Everyone you have talked to.</page.Description>
    <page.Actions><Button>Add contact</Button></page.Actions>
  </page.Header>
  <page.Body>…</page.Body>
</Page>
```

Do not name the block's parameter `p`. A binding with that name makes each `<p>` in the template
a call to it.

Render only the parts the screen has. A header without a `Nav` or `Actions` leaves no gap for
them. On a phone, the actions go below the title.

## Settings

`@variant="settings"` keeps the body in a column 48rem wide, in the middle of the page. The
header's text starts at the same line as the body.

<Example @name="page-settings" @title="Settings" />

## Sticky header and tabs

`<page.Header @sticky={{true}}>` keeps the header at the top while the body scrolls under it.
The header is then a [material](/getting-started/materials.md). In an App Shell, it sticks
below the shell's header. `HeaderFooter` is a row below the header's text, for tabs or filters.

<Example @name="page-tabs" @title="Sticky header and tabs" />

## RTL

Inside an element with `dir="rtl"`, the page lays out from right to left (see
[Direction](/primitives/direction.md)). The nav is on the right. The actions are on the left.

## API Reference

| Argument   | Type                    | Default | What it does                                      |
| ---------- | ----------------------- | ------- | ------------------------------------------------- |
| `@variant` | `"panel" \| "settings"` | `panel` | `settings` keeps the body in a readable column    |
| `@as`      | a tag name              | `div`   | The page's element, such as `section`             |
| `@name`    | `string`                |         | Its name, for `PageHarness` (`data-test-jn-name`) |

It yields its parts. Each takes `@as`.

| Part           | Element    | What it holds                                           |
| -------------- | ---------- | ------------------------------------------------------- |
| `Header`       | `<header>` | The parts below. `@sticky` keeps it at the top          |
| `Nav`          | `<div>`    | A back button, or a sidebar's trigger, before the title |
| `Title`        | `<h1>`     | The page's title; `@as="h2"` for another level          |
| `Description`  | `<p>`      | A line below the title, muted                           |
| `Actions`      | `<div>`    | The page's buttons, at the end of the header            |
| `HeaderFooter` | `<div>`    | A row below the header's text: tabs, or a filter bar    |
| `Body`         | `<div>`    | The page's content                                      |

### Data attributes

A page wraps a screen's content, so its elements have no `data-slot`. Style them by these
attributes.

| Part          | Attribute                    | Value                   |
| ------------- | ---------------------------- | ----------------------- |
| root          | `data-jn-page`               |                         |
| root          | `data-variant`               | its `@variant`          |
| root          | `data-test-jn`               | `page`                  |
| header        | `data-jn-page-header`        |                         |
| header        | `data-sticky`                | present while `@sticky` |
| nav           | `data-jn-page-nav`           |                         |
| title         | `data-jn-page-title`         |                         |
| description   | `data-jn-page-description`   |                         |
| actions       | `data-jn-page-actions`       |                         |
| header footer | `data-jn-page-header-footer` |                         |
| body          | `data-jn-page-body`          |                         |

### CSS variables

| Variable               | Default  | What it sets                                            |
| ---------------------- | -------- | ------------------------------------------------------- |
| `--page-inset`         | `1.5rem` | The space at the sides of the header and round the body |
| `--page-content-width` | `48rem`  | The width of a settings page's column                   |

## Accessibility

- The title is an `<h1>`. A page has one. If the page is not the top of the document's outline,
  pick the level with `@as`.
- The header is a `<header>`. Inside an App Shell's `<main>` it is not a banner landmark, so
  the shell's header stays the only one.
- `Page` adds no landmark of its own. Give it `@as="section"` and an `aria-label` when a region
  helps.

## Testing

`PageHarness` from `@ember-joinery/test-support` drives a page:

```ts
import { PageHarness } from '@ember-joinery/test-support'

const page = new PageHarness('contacts') // <Page @name="contacts">
await page.read('title').should.equal('Contacts')
```

| Member           | What it is                      |
| ---------------- | ------------------------------- |
| `variant`        | Its `@variant`                  |
| `title`          | Its title's text, or `''`       |
| `description`    | Its description's text, or `''` |
| `isHeaderSticky` | Whether its header is sticky    |
| `header`         | The header's element            |
| `nav`            | The nav's element               |
| `titleElement`   | The title's element             |
| `actions`        | The actions' element            |
| `headerFooter`   | The header footer's element     |
| `body`           | The body's element              |

A page wraps a screen, so the parts inside it belong to the components around them. To make a
page object, extend the harness. Then declare the screen's components with `@child`.
