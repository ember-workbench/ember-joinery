import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CheckboxHarness, LabelHarness, the } from '@ember-joinery/test-support'
import LabelRtl from 'docs-app/examples/label-rtl'

module('Example | label-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the checkbox on the right of its label', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><LabelRtl /></DirectionProvider>
      </template>,
    )
    const label = new LabelHarness()
    const terms = new CheckboxHarness()

    await label.read('text').should.equal('قبول الشروط والأحكام')
    // the label names the checkbox
    await terms.read('label').should.equal('قبول الشروط والأحكام')
    // the checkbox comes first, on the right
    await the((await terms.boxOf()).left >= (await label.boxOf()).right).should.be.true()

    await label.click()
    // a click on the label checks it
    await terms.read('isChecked').should.be.true()
    await a11yAudit()
  })
})
