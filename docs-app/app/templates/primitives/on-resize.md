# On Resize

`{{onResize}}` calls a function each time an element changes size, with its
`ResizeObserverEntry`. Every `{{onResize}}` in the app shares one `ResizeObserver`, which costs
much less than one for each. The browser's harmless "ResizeObserver loop" message does not fail
tests or reach error trackers. It is ember-primitives' `onResize`.

<Example @name="on-resize-measure" @title="A box that shows its size" />

## Usage

```gts
import { onResize } from '@ember-joinery/primitives/on-resize'

class Panel extends Component {
  @tracked width = 0
  measure = (entry: ResizeObserverEntry) => (this.width = entry.contentRect.width)

  <template>
    <div {{onResize this.measure}}>…</div>
  </template>
}
```

The function runs once at the start, when the element has a size, and on each change. If you
pass a new function, the old one stops. In JavaScript, use the same shared observer with
[`resizeObserver(this)`](/primitives/resize-observer.md).

## API

| Export                  | What it does                                            |
| ----------------------- | ------------------------------------------------------- |
| `{{onResize callback}}` | Calls `callback(entry)` at the start and on each resize |

### From ember-primitives

It is the same modifier. ember-primitives' `on-resize` also re-exports `ignoreROError`. Import
it from [`resize-observer`](/primitives/resize-observer.md), where it is in both.

## Testing

`settled()` waits for the first report. After a change of size, `waitForObservers()` from
`@ember-joinery/test-support` waits for the next:

```ts
import { waitForObservers } from '@ember-joinery/test-support'
import { ComponentHarness, Harness, role, testId } from '@harnessed-ts/core'
import { ember } from '@harnessed-ts/ember'

// <div data-testid="panel" {{onResize this.measure}}><output>{{this.width}}</output></div>
@Harness({ host: testId('panel') })
class PanelHarness extends ComponentHarness {
  async width(): Promise<string> {
    return this.elementBy(role('status')).text()
  }
}

panel.style.width = '300px'
await waitForObservers()
await new PanelHarness(ember()).width.should.equal('300')
```
