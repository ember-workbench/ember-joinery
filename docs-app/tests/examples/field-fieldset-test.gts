import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldSetHarness, InputHarness, the } from '@ember-joinery/test-support'
import FieldFieldset from 'docs-app/examples/field-fieldset'

module('Example | field-fieldset', function (hooks) {
  setupRenderingTest(hooks)

  test('an address under a legend, the city and postal code side by side', async function () {
    await render(<template><FieldFieldset /></template>)
    const address = new FieldSetHarness()

    await address.read('legend').should.equal('Address Information')
    await address.read('legendVariant').should.equal('legend')
    await address.read('description').should.equal('We need your address to deliver your order.')
    await the(address.fields.map(field => field.label)).should.eql([
      'Street Address',
      'City',
      'Postal Code',
    ])
    const [, city, zip] = address.fields
    const cityBox = await city!.boxOf()
    const zipBox = await zip!.boxOf()
    // on one row
    await the(Math.round(cityBox.top)).should.equal(Math.round(zipBox.top))
    // the postal code after the city
    await the(zipBox.left > cityBox.right).should.be.true()

    await city!.find(InputHarness).fillIn('New York')
    await city!.find(InputHarness).read('value').should.equal('New York')
    await a11yAudit()
  })
})
