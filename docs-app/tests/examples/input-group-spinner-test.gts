import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, SpinnerHarness } from '@ember-joinery/test-support'
import InputGroupSpinner from 'docs-app/examples/input-group-spinner'

module('Example | input-group-spinner', function (hooks) {
  setupRenderingTest(hooks)

  test('spinners and a turning icon beside the input, with text', async function () {
    await render(<template><InputGroupSpinner /></template>)
    const [searching, processing, saving, refreshing] = InputGroupHarness.findAll()
    await searching!.read('aligns').should.eql(['inline-end'])
    await searching!.find(SpinnerHarness).read('label').should.equal('Loading')
    await processing!.read('aligns').should.eql(['inline-start'])
    await saving!.read('texts').should.eql(['Saving...'])
    await saving!.find(SpinnerHarness).read('exists').should.be.true()
    await refreshing!.read('texts').should.eql(['Please wait...'])
    const loader = refreshing!.icons[0]!
    // animate-spin
    await refreshing!.styleOf(loader, 'animation-name').should.not.equal('none')
    await a11yAudit()
  })
})
