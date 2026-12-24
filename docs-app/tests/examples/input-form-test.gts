import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, SelectHarness, the } from '@ember-joinery/test-support'
import InputForm from 'docs-app/examples/input-form'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/input-form'

module('Example | input-form', function (hooks) {
  setupRenderingTest(hooks)

  test('name, email, phone, country and address, then Cancel and Submit', async function () {
    await render(<template><InputForm /></template>)
    const example = new Example()
    await example.read('labels').should.eql(['Name', 'Email', 'Phone', 'Country', 'Address'])

    await example.attributeOf('name', 'required').should.not.be.null()
    await example.attributeOf('email', 'type').should.equal('email')
    await example.attributeOf('phone', 'type').should.equal('tel')

    const country = new SelectHarness()
    await country.read('label').should.equal('Country')
    await country.read('valueText').should.equal('United States')
    const trigger = await country.boxOf('trigger')
    const phone = await example.boxOf('phone')
    // the select fills its column, as the phone input does
    await the(trigger.width).should.equal(phone.width)
    await country.open()
    await country.read('optionTexts').should.eql(['United States', 'United Kingdom', 'Canada'])
    await a11yAudit()
    await country.pressOption('ca')
    await country.read('valueText').should.equal('Canada')

    const cancel = new ButtonHarness({ index: 0 })
    await cancel.read('text').should.equal('Cancel')
    await cancel.read('variant').should.equal('outline')
    await new ButtonHarness({ index: 1 }).read('text').should.equal('Submit')
    await a11yAudit()
  })
})
