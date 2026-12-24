# Pull to Refresh

Refreshes scrolling content when the user pulls it down from the top.

shadcn/ui has no Pull to Refresh. Joinery's Pull to Refresh is its own component, for an
installed app on a phone or a tablet. It wraps the content, and shows the
[Spinner](/components/spinner.md) while it refreshes. It gives the app a `refresh` action for a
button.

<Example @name="pull-to-refresh-demo" @title="Pull to Refresh" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add pull-to-refresh
```

It also copies the components that it uses: Icon and Spinner.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { PullToRefresh } from '@ember-joinery/ember'
```

## Usage

```gts
<PullToRefresh @onRefresh={{this.reload}} class="h-full" as |pull|>
  <Button disabled={{pull.isRefreshing}} {{on "click" pull.refresh}}>Refresh</Button>
  {{#each this.messages as |message|}}…{{/each}}
</PullToRefresh>
```

The root is the scroll container: give it a height. When the content is at the top, a touch or a
pen can pull down. The indicator follows at half the speed of the finger. Past `@threshold` (64
pixels) the pull is armed, and a release calls `@onRefresh`. When `@onRefresh` returns a promise,
the refresh lasts until the promise settles. A mouse does not pull.

## A Refresh button

A touch gesture alone is not enough. A user with a keyboard, a mouse or a screen reader cannot
pull. The component yields `refresh`, `isRefreshing` and `state`. Always give a button that calls
`refresh`, as the example above does. With a button in the content, the keyboard can also reach
the scroll container.

## Scroll container

By default the root scrolls. It has `overscroll-behavior-y: contain`, so the browser's own pull
to refresh does not also run. With `@scroll="window"` the window scrolls the content. With
`@scrollElement` another element does. In both cases the component sets
`overscroll-behavior-y: contain` on that scroll container, and restores it later.

## Indicator

The `indicator` named block replaces the arrow and the spinner. It gets the `state` and the
`progress` of the pull, from 0 to 1.

```gts
<PullToRefresh @onRefresh={{this.reload}}>
  <:indicator as |pull|><Progress @value={{pull.progress}} /></:indicator>
  <:default as |pull|>…</:default>
</PullToRefresh>
```

The component sets `--jn-pull-distance` on the root: how far the indicator is pulled, in pixels.
Your CSS can use it, for example to move the content with the indicator.

## RTL

The indicator is in the middle, so it is the same right to left.

## API Reference

| Argument           | Type            | Default      | What it does                                               |
| ------------------ | --------------- | ------------ | ---------------------------------------------------------- |
| `@onRefresh`       | `() => unknown` |              | Called to refresh; it can return a promise                 |
| `@threshold`       | `number`        | `64`         | How far the indicator must go, in CSS pixels               |
| `@scroll`          | `"window"`      |              | The window scrolls the content                             |
| `@scrollElement`   | `HTMLElement`   |              | Another element scrolls the content                        |
| `@disabled`        | `boolean`       | `false`      | Whether it ignores a pull and `refresh`                    |
| `@refreshingLabel` | `string`        | `Refreshing` | What it announces when a refresh starts                    |
| `@updatedLabel`    | `string`        | `Updated`    | What it announces when a refresh ends                      |
| `@name`            | `string`        |              | Its name, for `PullToRefreshHarness` (`data-test-jn-name`) |

Its default block gets `{ refresh, isRefreshing, state }`, and its `indicator` block gets
`{ state, progress }`. It takes attributes on its root `<div>`. When `@onRefresh` fails, the
promise that `refresh` returns fails too, and the component announces nothing. A pull has no
caller, so the component takes the failure of a refresh that a pull started. Handle the error
in `@onRefresh`.

### Data attributes

| Part      | Attribute                           | Value                                      |
| --------- | ----------------------------------- | ------------------------------------------ |
| root      | `data-jn-pull-to-refresh`           | present                                    |
| root      | `data-state`                        | `idle`, `pulling`, `armed` or `refreshing` |
| root      | `data-scroll`                       | `root`, `window` or `element`              |
| root      | `data-disabled`                     | present while `@disabled`                  |
| root      | `data-test-jn`                      | `pull-to-refresh`                          |
| root      | `data-test-jn-wrapper`              | present: it wraps your content             |
| indicator | `data-jn-pull-to-refresh-indicator` | present                                    |
| status    | `data-jn-pull-to-refresh-status`    | present: the live region                   |

### CSS variables

| Variable                           | Default   | What it sets                              |
| ---------------------------------- | --------- | ----------------------------------------- |
| `--jn-pull-distance`               | `0px`     | Set by the component: the pull, in pixels |
| `--pull-to-refresh-indicator-size` | `2.25rem` | The size of the indicator                 |

## Keyboard interactions

The gesture has no key. Give a button that calls `refresh`. It works with `Enter` and `Space`, as
any button does.

## Accessibility

- A polite live region (`role="status"`) announces `Refreshing` and then `Updated`
  (`@refreshingLabel`, `@updatedLabel`).
- Assistive technology skips the indicator. The live region announces the refresh instead.
- The gesture works with a touch or a pen only, so the app must give a Refresh button.
- With `prefers-reduced-motion`, the indicator moves with no animation.

## Testing

`PullToRefreshHarness` from `@ember-joinery/test-support` drives it:

```ts
import { PullToRefreshHarness } from '@ember-joinery/test-support'

const feed = new PullToRefreshHarness('feed') // <PullToRefresh @name="feed">
await feed.refresh()
await feed.read('isRefreshing').should.be.true()
await feed.read('announcement').should.equal('Refreshing')
```

| Member           | What it is                                                                   |
| ---------------- | ---------------------------------------------------------------------------- |
| `state`          | `idle`, `pulling`, `armed` or `refreshing`                                   |
| `isRefreshing`   | Whether a refresh is in progress                                             |
| `announcement`   | What the live region says                                                    |
| `indicator`      | The indicator's element                                                      |
| `status`         | The live region's element                                                    |
| `pull(distance)` | Pulls down by that many pixels of finger movement (the indicator moves half) |
| `refresh()`      | Pulls far enough to refresh                                                  |
