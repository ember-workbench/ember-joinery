# Viewport

Watch for elements that scroll into view, without an `IntersectionObserver` for each.
`viewport()` is the app's shared observers. `InViewport` renders its block only when it comes
near the view. It is for content below the fold that is expensive to render. They are
ember-primitives' `viewport` and `InViewport`.

<Example @name="viewport-deferred" @title="Comments rendered as they scroll in" />

## Usage

```gts
import { InViewport } from '@ember-joinery/primitives/viewport'

<template>
  <InViewport @rootMargin="200px" class="chart-slot">
    <RevenueChart />
  </InViewport>
</template>
```

Until it comes near the view, `InViewport` renders an empty element (a `div`, or `@tagName`)
with its attributes. The observer watches this element. Give it the size that the content will
have, so the page does not jump. After the block renders, it stays. With `@mode="replace"`, the
block takes the element's place, and does not go inside it.

### Contain mode (the default)

The block renders inside `InViewport`'s element, which stays in the page around it:

<Example @name="viewport-contain" @title="Content in contain mode" />

### Replace mode

With `@mode="replace"`, the block takes the element's place, and the element goes:

<Example @name="viewport-replace" @title="Content in replace mode" />

### A custom tag name

`@tagName` picks the element (a `div` by default):

<Example @name="viewport-tag-name" @title="A section as the placeholder" />

### The shared observers

To observe elements yourself, use `viewport(this)`: one set of observers for each app (each
test, in tests):

<Example @name="viewport-visibility" @title="Watching an element with the shared observer" />

```ts
import { modifier } from 'ember-modifier'
import { viewport } from '@ember-joinery/primitives/viewport'

class Video extends Component {
  @tracked visible = false
  onChange = (entry: IntersectionObserverEntry) => (this.visible = entry.isIntersecting)

  watch = modifier(element => {
    const observers = viewport(this)
    observers.observe(element, this.onChange, { threshold: 0.5 })
    return () => observers.unobserve(element, this.onChange)
  })
}
```

Every element observed with the same options shares one `IntersectionObserver`. The callback
runs at the start, with where the element is. It runs again each time the element crosses into
or out of view (or past a threshold). Pass `unobserve` the same function, as with
`removeEventListener`.

## API

`InViewport`:

| Argument      | Type                     | Default   | What it does                                              |
| ------------- | ------------------------ | --------- | --------------------------------------------------------- |
| `@mode`       | `'contain' \| 'replace'` | `contain` | The block goes inside the element, or in its place        |
| `@tagName`    | `string`                 | `div`     | The element's tag                                         |
| `@rootMargin` | `string`                 | `0px`     | How near counts, as `IntersectionObserver`'s `rootMargin` |

`viewport(context).observe(element, callback, options?)` and `.unobserve(element, callback)`.
The options are `rootMargin` and `threshold`, as `IntersectionObserver` takes them.

### From ember-primitives

It is the same, plus `InViewport`'s `@rootMargin`. ember-primitives' `viewport` shares one
observer, and ignores the options that its docs describe. Joinery's uses them, with one observer
for each set of options.

## Testing

`settled()` waits for each observed element's first report. A scroll's reports come in the next
frame. Thus `@ember-joinery/test-support` has `scrollIntoView(target)`, which scrolls to an
element (or selector) as a user would and waits for them. For any other change, it has
`waitForObservers()`:

```ts
import { scrollIntoView } from '@ember-joinery/test-support'
import { ComponentHarness, Harness, role, testId } from '@harnessed-ts/core'
import { ember } from '@harnessed-ts/ember'

// The comments load when <InViewport data-test-comments> scrolls into view.
@Harness({ host: role('article') })
class ArticleHarness extends ComponentHarness {
  async commentCount(): Promise<number> {
    return this.elementBy(testId('comment')).count()
  }
}

await render(<template><Article /></template>)
const article = new ArticleHarness(ember())
await article.commentCount.should.equal(0)
await scrollIntoView('[data-test-comments]')
await article.commentCount.should.equal(3)
```

`InViewport` has no harness of its own, because it is a transparent wrapper. A component mark on
it would take its parts from the harness of the component around it.
