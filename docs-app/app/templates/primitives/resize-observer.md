# Resize Observer

`resizeObserver(this)` is the app's one `ResizeObserver`, to watch an element's size from
JavaScript. One observer for every element costs much less than one for each element. Also, the
browser's harmless "ResizeObserver loop" message does not fail tests or get to error trackers.
In a template, [`{{onResize}}`](/primitives/on-resize.md) uses it for you. It is
ember-primitives' `resizeObserver`.

<Example @name="resize-observer-demo" @title="An element that shows its size" />

## Usage

```ts
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { modifier } from 'ember-modifier'
import { resizeObserver } from '@ember-joinery/primitives/resize-observer'

class Chart extends Component {
  @tracked width = 0
  redraw = (entry: ResizeObserverEntry) => (this.width = entry.contentRect.width)

  watch = modifier(element => {
    const observer = resizeObserver(this)
    observer.observe(element, this.redraw)
    return () => observer.unobserve(element, this.redraw)
  })
}
```

The callback gets the element's size once at the start, when it has one, and on each change.
Pass `unobserve` the same function, as with `removeEventListener`. A second callback for an
element that is already observed also gets its current size. The first callback gets nothing
new.

## API

| Export                    | What it does                                                                      |
| ------------------------- | --------------------------------------------------------------------------------- |
| `resizeObserver(context)` | The app's shared observer (one per owner, so one per test)                        |
| `.observe(el, callback)`  | Calls `callback(entry)` at the start and each time `el` resizes                   |
| `.unobserve(el, cb)`      | Stops calling `cb` for `el`; the last one stops observing `el`                    |
| `ignoreROError()`         | Silences the "ResizeObserver loop" message (`resizeObserver` and anchoring do it) |
| `ResizeObservers` (class) | The type `resizeObserver()` returns                                               |

`context` is anything with an owner (a component, a route), or the owner itself.

### From ember-primitives

It is the same, with two differences. Joinery's `ignoreROError` also catches the message as an
`error` event on `window`, not only through `window.onerror`. Also, a new callback for an
element that is already observed gets its current size. ember-primitives' waits for the next
change.

## Testing

`settled()` waits for an element's first report. After a change of size, `waitForObservers()`
from `@ember-joinery/test-support` waits for the next.
