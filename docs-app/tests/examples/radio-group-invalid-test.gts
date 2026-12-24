import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, FieldSetHarness, RadioGroupHarness, the } from '@ember-joinery/test-support'
import RadioGroupInvalid from 'docs-app/examples/radio-group-invalid'

module('Example | radio-group-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('every choice invalid, in the destructive colour', async function () {
    await render(<template><RadioGroupInvalid /></template>)
    const set = new FieldSetHarness()
    const group = new RadioGroupHarness()

    await set.read('legend').should.equal('Notification Preferences')
    await the(group.options.map(value => group.isItemInvalid(value))).should.eql([true, true, true])
    await the(FieldHarness.findAll().every(field => field.isInvalid)).should.be.true()
    await group.read('labelOf', 'both').should.equal('Both Email & SMS')
    await group.choose('sms')
    await group.read('value').should.equal('sms')
    await a11yAudit()
  })
})
