# Slider

A control to choose a value, or a range, from within bounds. It is Radix's `Slider`, and also
covers ember-primitives'. This includes ranges and multiple thumbs, discrete values, vertical
sliders and a thumb with content of its own. It has no styles. The styled
[Slider](/components/slider.md) uses it.

<Example @name="slider-headless" @title="A price range, in steps" />

## Usage

```gts
import { array } from '@ember/helper'
import { Slider } from '@ember-joinery/primitives/slider'

<template>
  <Slider @defaultValue={{array 25 75}} @step={{5}} as |s|>
    <s.Track>
      <s.Range />
    </s.Track>
    {{#each s.thumbs as |thumb|}}
      <s.Thumb @index={{thumb.index}} />
    {{/each}}
  </Slider>
</template>
```

- **The value** is an array, one number for each thumb, controlled (`@value`, `@onValueChange`)
  or not (`@defaultValue`). A number also works, and `@onValueChange` then gets a number.
  `@onValueCommit` gets the value when a drag ends, or after a key moves it.
- **The thumbs** are `role="slider"` elements in the tab order. Render one for each value with
  `{{#each s.thumbs}}`. The list keeps the same objects as the values change, so the DOM stays.
  `<s.Thumb>` takes a block and shows it inside the thumb (for example, a tooltip with its
  value).
- **Discrete values.** Give `@step` an array, `@step={{array 0 10 20 50}}`, and the slider snaps
  to those values. As in ember-primitives, the values are evenly spaced along the track.
  `s.tickValues` yields them, sorted.
- **Placing.** The range and each thumb place themselves with an inline position, along logical
  edges (`inset-inline-start`, or `bottom` when vertical). Thus right to left flips them without
  a script. Make the root `position: relative` and the range `position: absolute`. The thumbs
  place themselves. As in Radix, a thumb stays inside the track. It touches the start at the min
  and the end at the max.
- **The pointer.** A press on the root moves the nearest thumb there, and a drag slides it. A
  thumb that you drag past another swaps with it (`@minStepsBetweenThumbs` keeps them apart).
- **Forms.** With `@fieldName`, each thumb has a hidden input with its value (`name[]` for
  several). An `input` event tells the form when the value changes.

For parts of your own, `defaultSliderThumbLabel(index, count, context?)` gives the default name
of a thumb. It uses the words of the context's [translator](/internationalization/index.md), or
English without one. `sliderPercent(value, min, max)` gives where a value sits.

## API

| Argument                 | Type                                                    | Default                   | What it does                                                 |
| ------------------------ | ------------------------------------------------------- | ------------------------- | ------------------------------------------------------------ |
| `@defaultValue`          | `number[] \| number`                                    | `[min]`                   | The first value, uncontrolled                                |
| `@value`                 | `number[] \| number`                                    |                           | The value, controlled                                        |
| `@onValueChange`         | `(value) => void`                                       |                           | Called with each new value, in the shape it was given        |
| `@onValueCommit`         | `(value) => void`                                       |                           | Called when a drag ends, or a key has moved it               |
| `@min`, `@max`           | `number`                                                | `0`, `100`                | The bounds (with a `@step` array, its first and last values) |
| `@step`                  | `number \| number[]`                                    | `1`                       | How far a step moves, or the values it snaps to              |
| `@minStepsBetweenThumbs` | `number`                                                | `0`                       | The fewest steps thumbs keep between them                    |
| `@orientation`           | `"horizontal" \| "vertical"`                            | `"horizontal"`            | Which way it runs                                            |
| `@disabled`              | `boolean`                                               | `false`                   | Whether it cannot be moved                                   |
| `@inverted`              | `boolean`                                               | `false`                   | Run the values the other way                                 |
| `@dir`                   | `"ltr" \| "rtl"`                                        | the document's            | The text direction                                           |
| `@getThumbLabel`         | `(index: number, count: number) => string \| undefined` | `defaultSliderThumbLabel` | Each thumb's name                                            |
| `@fieldName`, `@form`    | `string`                                                |                           | The form field, and the form's `id`                          |
| `@as`                    | tag name                                                | `span`                    | The root's tag                                               |
| `@name`                  | `string`                                                |                           | Its name, for `SliderHarness` (`data-test-jn-name`)          |

It yields:

| Yield                           | What it is                                                                        |
| ------------------------------- | --------------------------------------------------------------------------------- |
| `s.Track`                       | The rail: a `<span>` with `data-orientation` and `data-disabled`                  |
| `s.Range`                       | The filled part, placed between the start (or the first thumb) and the last thumb |
| `s.Thumb`                       | A thumb: `@index` (default 0), `@fieldName` for its own field name, and `@as`     |
| `s.thumbs`                      | One `{ index, value, percent }` per value, the same objects as they change        |
| `s.values`                      | The values, as numbers                                                            |
| `s.tickValues`                  | The `@step` array's values, sorted, or `null`                                     |
| `s.min`, `s.max`, `s.step`      | The bounds and the step                                                           |
| `s.orientation`, `s.isDisabled` | As given                                                                          |

The root carries `data-orientation`, `data-disabled` and `aria-disabled`, and takes attributes.
So does each part.

## Accessibility

Each thumb has `aria-valuemin`, `aria-valuenow`, `aria-valuemax` and `aria-orientation`. It also
has a name: `Value`, `Minimum` and `Maximum`, or `Value 2 of 3`. `@getThumbLabel`, or an
`aria-label` or `aria-labelledby` on the thumb, can give another name. The keys are the APG
slider pattern's (see the [styled Slider](/components/slider.md#keyboard-interactions)).

## Testing

```ts
import { SliderHarness } from '@ember-joinery/test-support'

const price = new SliderHarness()
await price.press('ArrowRight', { thumb: 0 })
await price.read('value').should.eql([50, 100])
```

See the styled [Slider](/components/slider.md#testing) for every member.
