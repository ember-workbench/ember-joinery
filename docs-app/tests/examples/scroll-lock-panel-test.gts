import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { isScrollLocked } from '@ember-joinery/primitives/scroll-lock'
import { DocumentHarness, the } from '@ember-joinery/test-support'
import ScrollLockPanel from 'docs-app/examples/scroll-lock-panel'
import { ScrollLockPanelHarness } from 'docs-app/tests/helpers/harnesses/examples/scroll-lock-panel'

/** A wheel turned over an element; whether the page cancelled it. */
function wheel(element: Element, deltaY: number): boolean {
  const event = new WheelEvent('wheel', { deltaY, bubbles: true, cancelable: true })
  element.dispatchEvent(event)
  return event.defaultPrevented
}

module('Example | scroll-lock-panel', function (hooks) {
  setupRenderingTest(hooks)

  test('the page stays put while the panel scrolls', async function () {
    await render(<template><ScrollLockPanel /></template>)
    const example = new ScrollLockPanelHarness()
    await example.toggle()

    await the(isScrollLocked()).should.be.true()
    await new DocumentHarness().attributeOf('body', 'data-scroll-locked').should.not.be.null()
    // outside the panel, nothing scrolls
    await the(wheel(example.part('toggle'), 100)).should.be.true()
    // the panel scrolls
    await the(wheel(example.panel!, 100)).should.be.false()
    // but not past its top
    await the(wheel(example.panel!, -100)).should.be.true()
    await a11yAudit()

    await example.toggle()
    // the page scrolls again
    await the(isScrollLocked()).should.be.false()
    await a11yAudit()
  })
})
