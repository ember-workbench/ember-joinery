import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { tab } from '@ember-joinery/test-support'
import DialogScrollableContent from 'docs-app/examples/dialog-scrollable-content'
import { Dialog } from 'docs-app/tests/helpers/harnesses/examples/dialog-scrollable-content'

module('Example | dialog-scrollable-content', function (hooks) {
  setupRenderingTest(hooks)

  test('the text scrolls under the header, and a keyboard can reach it', async function () {
    await render(<template><DialogScrollableContent /></template>)
    const dialog = new Dialog()
    await dialog.open()
    // it scrolls
    await dialog.read('scrolls').should.be.true()
    // the scrolling text takes focus first
    await dialog.isFocusedAt('scroller').should.be.true()
    await tab()
    // then the close button
    await dialog.isFocusedAt('closeButton').should.be.true()
    await a11yAudit()

    await dialog.close()
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
