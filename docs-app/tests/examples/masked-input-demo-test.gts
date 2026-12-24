import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness } from '@ember-joinery/test-support'
import { MaskedInputHarness } from '@ember-joinery/maskito/test-support'
import MaskedInputDemo from 'docs-app/examples/masked-input-demo'

module('Example | masked-input-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the phone and postal code masks shape what is typed', async function () {
    await render(<template><MaskedInputDemo /></template>)
    const phone = new MaskedInputHarness('phone')
    const postalCode = new MaskedInputHarness('postal-code')

    await phone.read('label').should.equal('Phone')
    await phone.fillIn('5551234567')
    // filled in at once, as autofill does
    await phone.read('value').should.equal('(555) 123-4567')

    await postalCode.typeText('k1a0b1x')
    // typed: the space goes in, the extra x does not
    await postalCode.read('value').should.equal('k1a 0b1')
    const [, field] = FieldHarness.findAll()
    await field!
      .read('description')
      .should.equal('A letter, a digit, a letter, then a space and the same again.')
    await a11yAudit()
  })
})
