# Carousel

A carousel with motion and swipe built with Embla.

<Example @name="carousel-demo" @title="Carousel" />

## About

The carousel component uses the [Embla Carousel](https://www.embla-carousel.com/) library.
Joinery uses the library's framework-agnostic core, `embla-carousel`. Upstream reaches the core
through `embla-carousel-react`.

## Installation

Carousel is an add-on, so it comes in its own package, with Embla as a dependency:

```bash
pnpm add @ember-joinery/carousel @ember-joinery/ember
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

It has no CSS of its own. Joinery's `joinery.css` (or any of its styles) styles its parts, as it
does every component. Import that CSS once (see [Installation](/getting-started/installation.md)).
Then import the component where you use it:

```gts
import { Carousel } from '@ember-joinery/carousel'
```

## Usage

```gts
<Carousel as |c|>
  <c.Content>
    <c.Item>...</c.Item>
    <c.Item>...</c.Item>
    <c.Item>...</c.Item>
  </c.Content>
  <c.Previous />
  <c.Next />
</Carousel>
```

## Composition

Use the following composition to build a `Carousel`. The carousel yields its parts
(`c.Content`), so they need no import of their own:

```text
Carousel
├── c.Content
│   ├── c.Item
│   └── c.Item
├── c.Previous
└── c.Next
```

## Sizes

To set the size of the items, you can use the `basis` utility class on the `c.Item`.

<Example @name="carousel-size" @title="Sizes" />

```gts
{{! 33% of the carousel width. }}
<Carousel as |c|>
  <c.Content>
    <c.Item class="basis-1/3">...</c.Item>
    <c.Item class="basis-1/3">...</c.Item>
    <c.Item class="basis-1/3">...</c.Item>
  </c.Content>
</Carousel>
```

```gts
{{! 50% on small screens and 33% on larger screens. }}
<Carousel as |c|>
  <c.Content>
    <c.Item class="md:basis-1/2 lg:basis-1/3">...</c.Item>
    <c.Item class="md:basis-1/2 lg:basis-1/3">...</c.Item>
    <c.Item class="md:basis-1/2 lg:basis-1/3">...</c.Item>
  </c.Content>
</Carousel>
```

Those are Tailwind's classes, as upstream's are. Without Tailwind, set `flex-basis` on the
items in your own CSS.

## Spacing

To set the spacing between the items, use a `pl-[VALUE]` utility on the `c.Item`. Use a negative
`-ml-[VALUE]` on the `c.Content`. The class on `c.Content` goes on the row of slides inside it,
as upstream's `className` does. Joinery's own spacing is logical (`-ms-4` and `ps-4`), so it
flips right to left. Use `-ms-` and `ps-` for your spacing to do the same.

<Example @name="carousel-spacing" @title="Spacing" />

```gts
<Carousel as |c|>
  <c.Content class="-ml-4">
    <c.Item class="pl-4">...</c.Item>
    <c.Item class="pl-4">...</c.Item>
    <c.Item class="pl-4">...</c.Item>
  </c.Content>
</Carousel>
```

```gts
<Carousel as |c|>
  <c.Content class="-ml-2 md:-ml-4">
    <c.Item class="pl-2 md:pl-4">...</c.Item>
    <c.Item class="pl-2 md:pl-4">...</c.Item>
    <c.Item class="pl-2 md:pl-4">...</c.Item>
  </c.Content>
</Carousel>
```

## Orientation

Use the `@orientation` argument to set the orientation of the carousel. A vertical carousel
needs a height. Put it on `c.Content`.

<Example @name="carousel-orientation" @title="Orientation" />

```gts
<Carousel @orientation="vertical" as |c|>
  {{! or "horizontal", the default }}
  <c.Content>
    <c.Item>...</c.Item>
    <c.Item>...</c.Item>
    <c.Item>...</c.Item>
  </c.Content>
</Carousel>
```

## Options

You can pass options to the carousel with the `@opts` argument. See the
[Embla Carousel docs](https://www.embla-carousel.com/api/options/) for more information.

```gts
import { hash } from '@ember/helper'

<template>
  <Carousel @opts={{hash align="start" loop=true}} as |c|>
    <c.Content>
      <c.Item>...</c.Item>
      <c.Item>...</c.Item>
      <c.Item>...</c.Item>
    </c.Content>
  </Carousel>
</template>
```

When the options change, the carousel reinitializes and keeps its place, as upstream's does.

## API

Use the `@setApi` argument to get an instance of the carousel API. The carousel calls it once,
with Embla's API, after it renders. Thus the function can set tracked state.

<Example @name="carousel-api" @title="API" />

```gts
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Carousel, type CarouselApi } from '@ember-joinery/carousel'

export default class Example extends Component {
  @tracked current = 0
  @tracked count = 0

  setApi = (api: CarouselApi) => {
    this.count = api.scrollSnapList().length
    this.current = api.selectedScrollSnap() + 1

    api.on('select', () => {
      this.current = api.selectedScrollSnap() + 1
    })
  }

  <template>
    <Carousel @setApi={{this.setApi}} as |c|>
      <c.Content>
        <c.Item>...</c.Item>
        <c.Item>...</c.Item>
        <c.Item>...</c.Item>
      </c.Content>
    </Carousel>
  </template>
}
```

`Carousel` also yields what upstream's `useCarousel()` returns, for parts of your own. These are
`c.api`, `c.canScrollPrev`, `c.canScrollNext`, `c.scrollPrev`, `c.scrollNext`, `c.scrollTo` and
`c.orientation`.

```gts
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button } from '@ember-joinery/ember'

<template>
  <Carousel as |c|>
    <c.Content>…</c.Content>
    <Button @variant="outline" {{on "click" (fn c.scrollTo 0)}}>Back to the start</Button>
  </Carousel>
</template>
```

## Events

You can listen to events with the API instance from `@setApi`.

```gts
import Component from '@glimmer/component'
import { Carousel, type CarouselApi } from '@ember-joinery/carousel'

export default class Example extends Component {
  setApi = (api: CarouselApi) => {
    api.on('select', () => {
      // Do something on select.
    })
  }

  <template>
    <Carousel @setApi={{this.setApi}} as |c|>
      <c.Content>
        <c.Item>...</c.Item>
        <c.Item>...</c.Item>
        <c.Item>...</c.Item>
      </c.Content>
    </Carousel>
  </template>
}
```

See the [Embla Carousel docs](https://www.embla-carousel.com/api/events/) for more information
about events.

## Plugins

You can use the `@plugins` argument to add plugins to the carousel.

```gts
import Component from '@glimmer/component'
import Autoplay from 'embla-carousel-autoplay'

export default class Example extends Component {
  plugins = [Autoplay({ delay: 2000 })]

  <template>
    <Carousel @plugins={{this.plugins}} as |c|>
      {{! ... }}
    </Carousel>
  </template>
}
```

A plugin belongs to one carousel. Thus make it once for each component, as upstream's `useRef`
does, not once for the module. Embla's plugins are framework-agnostic:
`pnpm add embla-carousel-autoplay`.

<Example @name="carousel-plugin" @title="Plugins" />

## RTL

Joinery's styles use logical properties. Inside an element with `dir="rtl"`, the carousel lays
out from right to left (see [Direction](/primitives/direction.md)). The previous button moves to
the right, and the next button moves to the left. Their arrows turn round.

<Example @name="carousel-rtl" @title="RTL" @dir="rtl" />

Upstream asks you to set Embla's `direction` option to match the text direction. Joinery's
carousel gets it from the nearest `dir`, and follows it when it changes. Thus you do not have to
set it. To force one, pass it in `@opts`:

```gts
<Carousel @opts={{hash direction="rtl"}} dir="rtl" as |c|>
  <c.Content>
    <c.Item>...</c.Item>
    <c.Item>...</c.Item>
    <c.Item>...</c.Item>
  </c.Content>
  <c.Previous />
  <c.Next />
</Carousel>
```

The arrow keys also follow the direction. Right to left, the left arrow goes to the next slide.

## API Reference

See the [Embla Carousel docs](https://www.embla-carousel.com/api/) for more information on
options, the API and plugins.

### Carousel

| Argument       | Type                                       | Default        | What it does                                                        |
| -------------- | ------------------------------------------ | -------------- | ------------------------------------------------------------------- |
| `@orientation` | `"horizontal" \| "vertical"`               | `"horizontal"` | Which way the slides run, and so Embla's axis                       |
| `@opts`        | `CarouselOptions` (Embla's options)        |                | Embla's options; without `direction`, the nearest `dir`'s           |
| `@plugins`     | `CarouselPlugin[]` (Embla plugins)         |                | Embla plugins, such as `Autoplay()`                                 |
| `@setApi`      | `(api: CarouselApi) => void`               |                | Called with Embla's API once the carousel exists                    |
| `@slideLabel`  | `(index: number, count: number) => string` | `"2 of 5"`     | Each slide's accessible name, from its place (from 1) and the count |
| `@as`          | tag name                                   | `div`          | The tag to render                                                   |
| `@name`        | `string`                                   |                | Its name, for `CarouselHarness` (`data-test-jn-name`)               |

It takes attributes on its element, `class` and `aria-label` included. `CarouselApi`,
`CarouselOptions` and `CarouselPlugin` are Embla's own types, exported under upstream's names.

### The parts

`Carousel` yields its parts and its state. Each part takes attributes, `class` included.

| Part         | Arguments                                       | What it is                                                                  |
| ------------ | ----------------------------------------------- | --------------------------------------------------------------------------- |
| `c.Content`  | `@as`                                           | Embla's viewport, and inside it the row of slides that its attributes go on |
| `c.Item`     | `@as`                                           | A slide, as wide as the carousel unless a `basis-*` class says otherwise    |
| `c.Previous` | `@variant`, `@size`, `@icon`, `@label`, `@name` | An outline icon Button before the slides, disabled at the first             |
| `c.Next`     | `@variant`, `@size`, `@icon`, `@label`, `@name` | An outline icon Button after the slides, disabled at the last               |

`c.Previous` and `c.Next` default to `@variant="outline"` and `@size="icon-sm"`, as upstream's
do. `@icon` replaces the chevron (any `lucide` icon). `@label` sets their hidden names, `Previous
slide` and `Next slide`. A slide's `@as` must be a tag that can be a group (`section`, `div`),
so not `li`.

| State                                | What it is                                                    |
| ------------------------------------ | ------------------------------------------------------------- |
| `c.api`                              | Embla's API, once the carousel exists; `undefined` until then |
| `c.orientation`                      | `"horizontal"` or `"vertical"`                                |
| `c.canScrollPrev`, `c.canScrollNext` | Whether there is a slide before, and after                    |
| `c.scrollPrev`, `c.scrollNext`       | Scroll to the previous or the next slide                      |
| `c.scrollTo`                         | Scrolls to a slide by index: `(fn c.scrollTo 2)`              |

### The part modifiers

`{{c.item}}`, `{{c.previous}}` and `{{c.next}}` make an element or component of your own a
slide or a button. It gets the same classes and attributes as the parts. The button modifiers
take `variant`, `size` and `name`. They also add a click that steps the carousel. `c.Content` is
two elements, so it has no modifier. For markup of your own throughout, use `{{embla}}`.

```gts
<Carousel as |c|>
  <c.Content>
    {{#each this.photos as |photo|}}
      <section {{c.item}}><img src={{photo.src}} alt={{photo.alt}} /></section>
    {{/each}}
  </c.Content>
  <MyButton {{c.previous variant="ghost"}}>Back</MyButton>
</Carousel>
```

### The `embla` modifier

The headless part of `Carousel`. It makes an element an Embla viewport, as
`embla-carousel-react`'s `useEmblaCarousel` does. The element's first child is the track, and the
track's children are the slides. It takes `options`, `plugins` and `onInit`. It reinitializes
when they change. It gets the direction from the nearest `dir`. It ends when its element leaves
the page.

```gts
import { embla } from '@ember-joinery/carousel'

<template>
  <div class="overflow-hidden" {{embla options=(hash loop=true) onInit=this.setApi}}>
    <div class="flex">
      {{#each this.slides as |slide|}}
        <div class="min-w-0 shrink-0 basis-full">{{slide}}</div>
      {{/each}}
    </div>
  </div>
</template>
```

### Data attributes

| Element                    | Attribute              | Value                                                                |
| -------------------------- | ---------------------- | -------------------------------------------------------------------- |
| `Carousel`                 | `class`                | `jn-carousel`                                                        |
|                            | `role`                 | `region`                                                             |
|                            | `aria-roledescription` | `carousel`                                                           |
|                            | `data-slot`            | `carousel`                                                           |
|                            | `data-orientation`     | its orientation                                                      |
|                            | `data-test-jn`         | `carousel`                                                           |
|                            | `data-test-jn-name`    | its `@name`                                                          |
| `c.Content`                | `class`                | `jn-carousel-content`, and `jn-carousel-container` on the row inside |
|                            | `data-slot`            | `carousel-content` (the row has none, as upstream's)                 |
|                            | `data-test-jn-part`    | `content`, and `container` on the row                                |
| `c.Item`                   | `class`                | `jn-carousel-item`                                                   |
|                            | `role`                 | `group`                                                              |
|                            | `aria-roledescription` | `slide`                                                              |
|                            | `aria-label`           | its place, `2 of 5` (`@slideLabel`), unless it has a name of its own |
|                            | `data-slot`            | `carousel-item`                                                      |
| `c.Previous`, `c.Next`     | `class`                | a Button's, and `jn-carousel-previous` or `jn-carousel-next`         |
|                            | `data-slot`            | `carousel-previous` or `carousel-next`                               |
|                            | `aria-controls`        | the content's `id`                                                   |
| the row, items and buttons | `data-orientation`     | the carousel's orientation, which their rules key on                 |
| each part                  | `data-test-jn-part`    | `content`, `container`, `item`, `previous` or `next`                 |

## Keyboard interactions

| Key                       | What it does                                                                         |
| ------------------------- | ------------------------------------------------------------------------------------ |
| `Tab`                     | Moves focus to the buttons, and to what the slides hold                              |
| `Enter`, `Space`          | On a button, moves to the previous or next slide                                     |
| `ArrowLeft`, `ArrowRight` | Anywhere inside the carousel: the previous and the next slide; flipped right to left |
| `ArrowUp`, `ArrowDown`    | In a vertical carousel: the previous and the next slide                              |

The arrow keys work from anything focused inside the carousel, as upstream's do. A text field is
the exception: it keeps them to move its caret. Upstream's carousel takes only the left and right
arrows, the same way in both directions. Joinery flips them right to left. A vertical carousel
also takes the up and down arrows. Focus that tabs into a slide out of view brings that slide
into view (Embla's `watchFocus`).

## Accessibility

It follows the [APG carousel pattern](https://www.w3.org/WAI/ARIA/apg/patterns/carousel/):

- The carousel is a `region` described as a `carousel`. Name it with `aria-label` (or
  `aria-labelledby`). A page with more than one carousel needs a name for each, and the guide's
  examples have names.
- Each slide is a `group` described as a `slide`. Its name is its place (`2 of 5`). Upstream's
  slides do not have this name. Give `@slideLabel` for another language, or a slide its own
  `aria-label`.
- The previous and next buttons have names (visually hidden `Previous slide`, `Next slide`).
  They control the content (`aria-controls`), and are disabled at either end. They are
  `type="button"`, so in a form they do not submit. Upstream's buttons would submit.
- An autoplaying carousel (the Plugins example) must stop when the pointer is over it or focus
  is inside it. Autoplay's `stopOnInteraction` and `stopOnFocusIn` and the example's
  `mouseenter` do this.

## Testing

`CarouselHarness` from `@ember-joinery/carousel/test-support` drives a `Carousel`. It reads
which slides are in view from where the browser draws them, as a user sees them. It moves the
carousel the ways a user does. Every action waits for the carousel to stop:

```ts
import { CarouselHarness } from '@ember-joinery/carousel/test-support'

const carousel = new CarouselHarness('gallery') // <Carousel @name="gallery">
await carousel.read('slidesInView').should.eql([0])
await carousel.scrollNext()
await carousel.press('ArrowRight')
await carousel.swipe('previous')
await carousel.read('slidesInView').should.eql([1])
```

| Member                           | What it is                                                           |
| -------------------------------- | -------------------------------------------------------------------- |
| `orientation`, `direction`       | `horizontal` or `vertical`; `ltr` or `rtl`                           |
| `label`, `roleDescription`       | Its accessible name, and `carousel`                                  |
| `content`, `container`           | Embla's viewport, and the row of slides inside it                    |
| `slides`, `slideCount`           | The slides, and how many                                             |
| `slideLabels`, `slideTexts`      | Each slide's accessible name, and its text                           |
| `slidesInView`, `currentSlide`   | The slides at least half in view, by index, and the first of them    |
| `previous`, `next`               | The buttons (`null` without them)                                    |
| `canScrollPrev`, `canScrollNext` | Whether each button can be used                                      |
| `scrollPrev()`, `scrollNext()`   | Click a button                                                       |
| `press(key)`                     | Presses a key inside it, focusing a button first if focus is outside |
| `swipe(to)`, `drag(distance)`    | Swipe to the `next` or `previous` slide; or drag by so many pixels   |
| `waitForSlide(index)`            | Waits for a slide to come into view, as when autoplay moves it       |

`settled()`, and so every `@ember/test-helpers` action, waits while a carousel is moving. Thus
any test sees its slides where they stop. Each example's Test tab has a whole test.

## Upstream

shadcn/ui's [Carousel](https://ui.shadcn.com/docs/components/radix/carousel), from
`apps/v4/registry/bases/radix/ui/carousel.tsx` at shadcn-ui/ui@8ab2771, in the Nova style.
