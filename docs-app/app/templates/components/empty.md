# Empty

Use the Empty component to show an empty state.

<Example @name="empty-demo" @title="Empty" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add empty
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Empty } from '@ember-joinery/ember'
```

## Usage

```gts
import { FolderCode } from 'lucide'
import { Button, Empty, Icon } from '@ember-joinery/ember'

<template>
  <Empty as |e|>
    <e.Header>
      <e.Media @variant="icon">
        <Icon @icon={{FolderCode}} />
      </e.Media>
      <e.Title>No data</e.Title>
      <e.Description>No data found</e.Description>
    </e.Header>
    <e.Content>
      <Button>Add data</Button>
    </e.Content>
  </Empty>
</template>
```

## Composition

Use the following composition to build an `Empty` state. The component yields its parts
(`e.Header`), so they need no import of their own:

```text
Empty
├── e.Header
│   ├── e.Media
│   ├── e.Title
│   └── e.Description
└── e.Content
```

## Outline

Use the `border` utility class to create an outline empty state. The empty state's border is already
dashed, with no width, so it needs only a width. Without Tailwind, set `border-width: 1px` in your
own CSS.

<Example @name="empty-outline" @title="Outline" />

## Background

Use the `bg-*` and `bg-gradient-*` utilities to add a background to the empty state.

<Example @name="empty-background" @title="Background" />

## Avatar

Use `e.Media` to show an avatar in the empty state.

<Example @name="empty-avatar" @title="Avatar" />

## Avatar Group

Use `e.Media` to show an avatar group in the empty state.

<Example @name="empty-avatar-group" @title="Avatar Group" />

## InputGroup

You can add an [`InputGroup`](/components/input-group.md) component to `e.Content`.

<Example @name="empty-input-group" @title="Input Group" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, the empty state lays
out from right to left (see [Direction](/primitives/direction.md)). A row of actions runs from the
right. Mirror an arrow with `rtl:rotate-*` in a Tailwind app, or with your own `[dir="rtl"]` rule.

<Example @name="empty-rtl" @title="RTL" @dir="rtl" />

## API Reference

### Empty

The main component of the empty state. It fills the available space (`flex-1`) and centres what it
holds.

| Argument | Type     | Default | What it does                                       |
| -------- | -------- | ------- | -------------------------------------------------- |
| `@as`    | tag name | `div`   | The tag to render                                  |
| `@name`  | `string` |         | Its name, for `EmptyHarness` (`data-test-jn-name`) |

It takes attributes on its element, `class` included.

### The parts

`Empty` yields its parts. Each takes `@as`, a tag to render instead of `div`
(`<e.Title @as="h2">`), and attributes, `class` included.

| Part            | What it is                                                           |
| --------------- | -------------------------------------------------------------------- |
| `e.Header`      | Wraps the empty media, title, and description                        |
| `e.Media`       | The media of the empty state, such as an icon, an image or an avatar |
| `e.Title`       | The title of the empty state, in the theme's heading font            |
| `e.Description` | The description of the empty state; a link in it is underlined       |
| `e.Content`     | The content of the empty state, such as a button, an input or a link |

`e.Media` also takes `@variant`:

| Argument   | Type                  | Default     | What it does                              |
| ---------- | --------------------- | ----------- | ----------------------------------------- |
| `@variant` | `"default" \| "icon"` | `"default"` | `icon` puts an icon on a small muted tile |

```gts
<e.Media @variant="icon">
  <Icon @icon={{Bell}} />
</e.Media>
```

### The part modifiers

The component also yields each part as a modifier. A modifier makes an element or component of your
own that part, with the same classes and attributes. The modifiers are `{{e.header}}`,
`{{e.title}}`, `{{e.description}}`, `{{e.content}}`, and `{{e.media}}`, which takes `variant=`.

```gts
<Empty as |e|>
  <e.Header>
    <img src="/empty.svg" alt="" {{e.media}} />
    <h2 {{e.title}}>No results</h2>
  </e.Header>
</Empty>
```

### Data attributes

| Element         | Attribute           | Value                                                  |
| --------------- | ------------------- | ------------------------------------------------------ |
| `Empty`         | `class`             | `jn-empty`                                             |
|                 | `data-slot`         | `empty`                                                |
|                 | `data-test-jn`      | `empty`                                                |
|                 | `data-test-jn-name` | its `@name`                                            |
| `e.Header`      | `class`             | `jn-empty-header`                                      |
|                 | `data-slot`         | `empty-header`                                         |
| `e.Media`       | `class`             | `jn-empty-media jn-empty-media-<variant>`              |
|                 | `data-slot`         | `empty-icon`, as upstream's, whatever it holds         |
|                 | `data-variant`      | its `@variant`                                         |
| `e.Title`       | `class`             | `jn-empty-title jn-font-heading`                       |
|                 | `data-slot`         | `empty-title`                                          |
| `e.Description` | `class`             | `jn-empty-description`                                 |
|                 | `data-slot`         | `empty-description`                                    |
| `e.Content`     | `class`             | `jn-empty-content`                                     |
|                 | `data-slot`         | `empty-content`                                        |
| each part       | `data-test-jn-part` | `header`, `media`, `title`, `description` or `content` |

## Keyboard interactions

An empty state has no keyboard interactions of its own, and it does not take focus. Its buttons and
links are in the tab order as usual.

## Accessibility

- The media's icon is decorative (an `<Icon>` without `@label`). The title says what the state
  means. An image that adds information needs its own `alt`.
- The title is a `div` unless you give it `@as`. If the empty state fills a page or section, make
  the title a heading at the correct level (`<e.Title @as="h2">`).
- An icon-only button or link in the content needs `aria-label`.

## Testing

`EmptyHarness` from `@ember-joinery/test-support` finds an empty state (`data-test-jn="empty"`):

```ts
import { ButtonHarness, EmptyHarness } from '@ember-joinery/test-support'

const empty = new EmptyHarness('projects') // <Empty @name="projects">
await empty.read('title').should.equal('No Projects Yet')
await empty.find(ButtonHarness).click()
```

| Member         | What it is                                                         |
| -------------- | ------------------------------------------------------------------ |
| `title`        | Its title's text, or `''`                                          |
| `description`  | Its first description's text, or `''`                              |
| `descriptions` | Every description's text, in order (one in the header, one below…) |
| `text`         | All the text it shows                                              |
| `mediaVariant` | The media's `@variant`, or `null` without media                    |
| `header`       | The header's element (throws when there is none)                   |
| `media`        | The media's element (throws when there is none)                    |
| `content`      | The content's element (throws when there is none)                  |

## Upstream

shadcn/ui's [Empty](https://ui.shadcn.com/docs/components/radix/empty), from
`apps/v4/registry/bases/radix/ui/empty.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
