import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CheckboxHarness, FieldHarness, the } from '@ember-joinery/test-support'
import CheckboxRtl from 'docs-app/examples/checkbox-rtl'

module('Example | checkbox-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, each checkbox on the right of its label', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CheckboxRtl /></DirectionProvider>
      </template>,
    )
    const [terms, described, disabled, card] = FieldHarness.findAll()
    const box = terms!.find(CheckboxHarness)

    await box.read('label').should.equal('قبول الشروط والأحكام')
    // the checkbox comes first, on the right
    const label = await terms!.boxOf('labelElement')
    await the((await box.boxOf()).left > label.right).should.be.true()
    await described!.find(CheckboxHarness).read('isChecked').should.be.true()
    await described!
      .read('description')
      .should.equal('بالنقر على هذا المربع، فإنك توافق على الشروط.')
    await disabled!.find(CheckboxHarness).read('isDisabled').should.be.true()
    await card!.read('label').should.equal('تفعيل الإشعارات')
    await card!.find(CheckboxHarness).check()
    await card!.find(CheckboxHarness).read('isChecked').should.be.true()
    await a11yAudit()
  })
})
