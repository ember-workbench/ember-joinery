import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, EmptyHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import SpinnerEmpty from 'docs-app/examples/spinner-empty'

module('Example | spinner-empty', function (hooks) {
  setupRenderingTest(hooks)

  test('a spinner as the empty state media', async function () {
    await render(<template><SpinnerEmpty /></template>)
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('Processing your request')
    await empty.read('mediaVariant').should.equal('icon')
    const spinner = empty.find(SpinnerHarness)
    await spinner.read('label').should.equal('Loading')
    // in the media tile
    await the(empty.media.contains(spinner.element)).should.be.true()
    // its own size-4
    await spinner.styleOf('element', 'width').should.equal('16px')
    const cancel = empty.find(ButtonHarness)
    await cancel.read('label').should.equal('Cancel')
    await cancel.read('size').should.equal('sm')
    await a11yAudit()
  })
})
