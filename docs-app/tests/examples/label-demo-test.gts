import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, LabelHarness } from '@ember-joinery/test-support'
import LabelDemo from 'docs-app/examples/label-demo'

module('Example | label-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a label names its checkbox, and a click on it toggles the checkbox', async function () {
    await render(<template><LabelDemo /></template>)
    const label = new LabelHarness()
    const terms = new CheckboxHarness()

    await label.read('text').should.equal('Accept terms and conditions')
    // it labels the checkbox
    await label.read('control').should.equal(terms.element)
    await terms.read('label').should.equal('Accept terms and conditions')
    await terms.read('isChecked').should.be.false()

    await label.click()
    // a click on the label checks it
    await terms.read('isChecked').should.be.true()
    await label.click()
    // and another unchecks it
    await terms.read('isChecked').should.be.false()
    await a11yAudit()
  })
})
