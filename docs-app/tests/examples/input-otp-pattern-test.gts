import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputOTPHarness, LabelHarness } from '@ember-joinery/test-support'
import InputOTPPattern from 'docs-app/examples/input-otp-pattern'

/** The field, with a check on its width. */
class FitField extends FieldHarness {
  /** Whether the field is narrower than the box it is in. */
  get isNarrowerThanParent(): boolean {
    return this.element.offsetWidth < this.element.parentElement!.clientWidth
  }
}

module('Example | input-otp-pattern', function (hooks) {
  setupRenderingTest(hooks)

  test('a labelled six-digit code that takes digits only', async function () {
    await render(<template><InputOTPPattern /></template>)
    const field = new FitField()
    const otp = field.find(InputOTPHarness)
    // the FieldLabel names it
    await otp.read('label').should.equal('Digits Only')
    await field.read('control').should.equal(otp.input)
    await otp.read('maxLength').should.equal(6)
    await otp.attributeOf('input', 'pattern').should.equal('^\\d+$')
    await otp.attributeOf('input', 'inputmode').should.equal('numeric')
    // w-fit: not the full width a Field takes by default
    await field.read('isNarrowerThanParent').should.be.true()

    await field.find(LabelHarness).click()
    // a press on the label focuses it
    await otp.read('isFocused').should.be.true()
    await otp.typeIn('12ab34')
    // letters are refused
    await otp.read('value').should.equal('1234')
    await a11yAudit()
  })
})
