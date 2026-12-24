# Rating

A rating, such as stars out of five, as ember-primitives' Rating. It is a
`<fieldset role="radiogroup">` of native radios, one for each item. You can control it, or leave
it to keep its own value. It has half ratings, a readonly mode and a display-only mode. It has
no styles. The styled [Rating](/components/rating.md) uses it.

<Example @name="rating-headless" @title="A rating of your own" />

## Usage

```gts
import { Rating } from '@ember-joinery/primitives/rating'

<template>
  <Rating @defaultValue={{2}} @onValueChange={{this.rate}} @icon="★">
    <:label>Rate me</:label>
  </Rating>
</template>
```

- **State.** `@value` with `@onValueChange` controls it. `@defaultValue` starts it, and then it
  keeps its own value. A pick of the rating that it already has clears it to `0`.
- **Items.** `@max` (default 5) and `@step` (default 1) make the items: `@step={{0.5}}` gives an
  item to each half. Each item is a `<span>` with `data-number` and `data-percent-selected`. It
  also has `data-selected` while the rating reaches it. The span holds its radio and a
  `<label>`: its name, and the icon hidden from assistive technology.
- **Icons.** `@icon` is a string (default `★`), or a component given `@value`, `@isSelected`,
  `@percentSelected` and `@readonly` (`RatingIconSignature`).
- **Your own layout.** With a block it yields `{ value, max, total, values, name, isReadonly,
isChangeable, needsSummary, summary, Stars, Item, Range }`. `<r.Stars @icon={{MyStar}} />`
  renders every item, and `<r.Item @value={{n}} as |item|>` renders one. `<r.Range />` renders a
  range input for finer values.
- **Readonly and display only.** `@readonly` cancels every pick, also a pick with the arrow
  keys. `@interactive={{false}}` shows `@value` only. Assistive technology gets a summary of it
  from `@summary` (default "Rated 3 out of 5"). If the `<:label>` block shows the value, there
  is no summary.
- **Forms.** Its radios share a name of their own, or `@formName`, so a form submits the
  rating.

## Display only

ember-primitives' display-only demo, in three ways. The first rating only says its value for
assistive technology. The `<:label>` block of the second shows the value. The third has its own
block, which lays out `rating.Stars` beside the value. A display-only rating is readonly, so a
click changes nothing.

<Example @name="rating-headless-display" @title="Display only" />

## A component for each icon

`@icon` takes a component, which each item renders with its `@value`, `@isSelected`,
`@percentSelected` and `@readonly` (`RatingIconSignature`). Here each item shows its value, and
turns over while the rating reaches it.

<Example @name="rating-headless-icon" @title="Custom component" />

## No styles

The block lays the rating out: `{{rating.value}} of {{rating.total}}` above `rating.Stars`,
which draws every item with the `@icon` that it gets. Only the layout of the items styles it.
The block form has no label of its own, so name it with `aria-label` or a `<legend>`.

<Example @name="rating-headless-no-styles" @title="No styles" />

## API

| Argument         | Type                           | Default             | What it does                    |
| ---------------- | ------------------------------ | ------------------- | ------------------------------- |
| `@value`         | `number`                       |                     | The rating, controlled          |
| `@defaultValue`  | `number`                       | `0`                 | The first rating, uncontrolled  |
| `@onValueChange` | `(value: number) => void`      |                     | Called with each rating picked  |
| `@max`           | `number`                       | `5`                 | The highest rating              |
| `@step`          | `number`                       | `1`                 | What each item adds             |
| `@readonly`      | `boolean`                      | `false`             | Whether it cannot be changed    |
| `@interactive`   | `boolean`                      | `true`              | Whether it is a control at all  |
| `@disabled`      | `boolean`                      | `false`             | A `<fieldset disabled>`         |
| `@icon`          | `string` or a component        | `★`                 | What each item shows            |
| `@itemLabel`     | `(value: number) => string`    | `1 star`, `2 stars` | Each item's name                |
| `@summary`       | `({ value, total }) => string` | `Rated 3 out of 5`  | What a display-only rating says |
| `@formName`      | `string`                       | one of its own      | The radios' `name`              |
| `@name`          | `string`                       |                     | Its name, for `RatingHarness`   |

The root renders `role="radiogroup"`, `aria-readonly`, `data-value`, `data-total`,
`data-readonly`, `data-disabled` and `data-test-jn="rating"`. For a layout of your own, the
module exports `ratingValues(max, step)` and `ratingPercent(item, value, step)`.

## Accessibility

Name it with the `<:label>` block (a `<legend>`) or `aria-label`. Each radio gets its name from
its value. A `rating.Range` needs its own `aria-label`. The keyboard is the browser's, as for
any group of native radios: see the styled
[Rating](/components/rating.md#keyboard-interactions)'s table. Each item's icon is in its label
but hidden from assistive technology, so an `@icon` component needs no name. A display-only
rating says its rating with `@summary`, unless its `<:label>` block or own block shows it.

## Testing

```ts
import { RatingHarness } from '@ember-joinery/test-support'

const rating = new RatingHarness()
await rating.select(3)
await rating.read('stars').should.equal('★ ★ ★ ☆ ☆')
await rating.read('starTexts').should.equal('★ ★ ★ ★ ★') // each item's icon, as it is drawn
```

The [Rating](/components/rating.md#testing) page lists its members.

## Upstream

ember-primitives' [Rating](https://github.com/universal-ember/ember-primitives/blob/9584c783bae34e6f0b628ec09a1e1f3cbdb4107e/ember-primitives/src/components/rating/rating.gts) at
universal-ember/ember-primitives@9584c78 (0.64.2). Its `@onChange` is `@onValueChange` here.
