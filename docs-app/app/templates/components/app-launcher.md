# App Launcher

The home screen of a set of apps: groups of tiles, each with an icon, a name and a description.

shadcn/ui has no App Launcher. This is Joinery's own, in the theme's tokens.

<Example @name="app-launcher-demo" @title="App Launcher" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add app-launcher
```

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { AppLauncher } from '@ember-joinery/ember'
```

## Usage

```gts
<AppLauncher as |launcher|>
  <launcher.Group @title="Work" as |group|>
    <group.App as |app|>
      <app.Icon><img src="/mail.svg" alt="" /></app.Icon>
      <app.Link href="/mail">Mail</app.Link>
      <app.Description>Read and write messages.</app.Description>
    </group.App>
  </launcher.Group>
</AppLauncher>
```

A `Group` with no `@title` has no heading.

## The link

The link covers the whole tile, so a press at each point of the tile opens the app. For an app in
the same Ember app, put `app.link` on a `LinkTo`:

```gts
<LinkTo @route="mail" {{app.link}}>Mail</LinkTo>
```

For an app on a different site, use `app.Link` with an `href`.

## An app that is not available

Use `app.Title` in place of the link. The tile is then quiet, and it has no focus stop. Tell the
person why, for example with a [Badge](/components/badge.md). The first example above has one.

## Your own content

Other content goes under the description, such as counts. Put a text in an element, for example a
`<p>`. A control in it, such as a button, a link or a checkbox, stays above the link of the tile, so
it does its own action. A disabled control does nothing.

<Example @name="app-launcher-content" @title="App Launcher with a button" />

## The icon

An `<img>` fills the icon. An [Icon](/components/icon.md) is in the middle, on a background. Set
the two colours with CSS variables, on one icon or on the whole launcher. Set the size on one app
or on the whole launcher.

## RTL

Inside an element with `dir="rtl"`, the launcher lays out from right to left (see
[Direction](/primitives/direction.md)). The icon is on the right.

## API Reference

| Argument | Type     | Default | What it does                                             |
| -------- | -------- | ------- | -------------------------------------------------------- |
| `@name`  | `string` |         | Its name, for `AppLauncherHarness` (`data-test-jn-name`) |

It takes attributes on its `<div>`. It yields `Group`, which yields `App`, which yields the parts
of an app. Each one takes attributes on its element.

| Part          | Argument   | What it is                                                               |
| ------------- | ---------- | ------------------------------------------------------------------------ |
| `Group`       | `@title`   | A `<section>`, with a heading that names it when it has a title          |
|               | `@titleAs` | The tag of the heading: `h2` by default                                  |
| `App`         |            | One app: an `<li>`                                                       |
| `Icon`        |            | The icon, a decoration (`aria-hidden`)                                   |
| `Link`        |            | The name of the app, as an `<a>` that covers the tile                    |
| `link`        |            | The same as a modifier, for a `LinkTo`                                   |
| `Title`       |            | The name of an app that is not available: a `<span>`, in place of `Link` |
| `Description` |            | A `<p>` under the name                                                   |

### Data attributes

| Part      | Attribute                     | Value                                                                              |
| --------- | ----------------------------- | ---------------------------------------------------------------------------------- |
| root      | `data-jn-app-launcher`        | present                                                                            |
| root      | `data-test-jn`                | `app-launcher`                                                                     |
| root      | `data-test-jn-wrapper`        | present: it wraps your content                                                     |
| each part | `data-jn-app-launcher-<part>` | present: `group`, `heading`, `list`, `app`, `icon`, `link`, `title`, `description` |

### CSS variables

| Variable                         | Default             | What it sets                                         |
| -------------------------------- | ------------------- | ---------------------------------------------------- |
| `--app-launcher-app-width`       | `16rem`             | The smallest width of an app, which sets the columns |
| `--app-launcher-icon-size`       | `2.75rem`           | The width and height of an icon                      |
| `--app-launcher-icon-background` | `var(--muted)`      | The background of an icon                            |
| `--app-launcher-icon-color`      | `var(--foreground)` | The colour of an `<Icon>` in it                      |

## Keyboard interactions

| Key     | What it does                                                   |
| ------- | -------------------------------------------------------------- |
| `Tab`   | Goes to the next link or control. The ring is around the tile. |
| `Enter` | Opens the app                                                  |

## Accessibility

- Each group is a list, so a screen reader tells how many apps there are.
- A group with a title is a region with that name. Set `@titleAs` to agree with the headings of
  the page.
- The accessible name of a link is the name of the app. Its description is separate text.
- An app that is not available keeps the contrast of its text.

## Testing

`AppLauncherHarness` from `@ember-joinery/test-support` reads a launcher and opens an app:

```ts
import { AppLauncherHarness } from '@ember-joinery/test-support'

const launcher = new AppLauncherHarness('apps') // <AppLauncher @name="apps">
await launcher.read('apps').should.eql(['Mail', 'Calendar'])
await launcher.open('Mail')
```

| Member                | What it is                                                                 |
| --------------------- | -------------------------------------------------------------------------- |
| `groups`              | Each group: its `title` (or `null`) and the names of its `apps`            |
| `apps`                | The name of each app, in order                                             |
| `available`           | The name of each app that has a link                                       |
| `app(name)`           | The element of the first app with this name. It throws when there is none. |
| `linkOf(name)`        | The link of an app, or `null`                                              |
| `iconOf(name)`        | The icon of an app, or `null`                                              |
| `descriptionOf(name)` | The text of the description, or `''`                                       |
| `open(name)`          | Follows the link of an app                                                 |
| `groupElements`       | The element of each group, in order                                        |
| `appElements`         | The element of each app, in order                                          |
