import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, TitleBarHarness, WindowFrameHarness } from '@ember-joinery/test-support'
import TitleBarDemo from 'docs-app/examples/title-bar-demo'

/** The inbox's title bar: a page object, with the button at each side. */
class InboxBar extends TitleBarHarness {
  /** The button in the leading part. */
  get leadingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.leading! })
  }

  /** The button in the trailing part. */
  get trailingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.trailing! })
  }
}

module('Example | title-bar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a unified title bar with mock controls, a title and a subtitle', async function () {
    await render(<template><TitleBarDemo /></template>)
    const bar = new InboxBar()

    await bar.read('title').should.equal('Inbox')
    await bar.read('subtitle').should.equal('3 messages')
    await bar.read('variant').should.equal('unified')
    await bar.read('controls').should.equal('none')
    await bar.read('isDraggable').should.be.true()
    await bar.attributeOf('trafficLights', 'aria-hidden').should.equal('true')
    await bar.leadingButton.attributeOf('element', 'aria-label').should.equal('Toggle sidebar')
    await bar.trailingButton.attributeOf('element', 'aria-label').should.equal('Share')
    // the title names the window
    await new WindowFrameHarness().read('label').should.equal('Inbox')
    await a11yAudit()
  })
})
