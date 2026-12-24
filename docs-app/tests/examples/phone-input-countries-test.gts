import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PhoneInputHarness } from '@ember-joinery/maskito/test-support'
import PhoneInputCountries from 'docs-app/examples/phone-input-countries'

module('Example | phone-input-countries', function (hooks) {
  setupRenderingTest(hooks)

  test('the picker offers the countries given, in their order', async function () {
    await render(<template><PhoneInputCountries /></template>)
    const phone = new PhoneInputHarness('phone')
    await phone.read('country').should.equal('SE')
    await phone.countries().should.eql(['DK', 'FI', 'IS', 'NO', 'SE'])
    await phone.picker.pressOption('NO')
    await phone.typeText('41234567')
    await phone.read('value').should.equal('+47 41 23-45-67')
    await a11yAudit()
  })
})
