import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, LabelHarness, RadioGroupHarness, the } from '@ember-joinery/test-support'
import RadioGroupDescription from 'docs-app/examples/radio-group-description'

module('Example | radio-group-description', function (hooks) {
  setupRenderingTest(hooks)

  test('each choice with a description beside its radio', async function () {
    await render(<template><RadioGroupDescription /></template>)
    const spacing = new RadioGroupHarness()

    await spacing.read('options').should.eql(['default', 'comfortable', 'compact'])
    await spacing.read('value').should.equal('comfortable')
    await the(FieldHarness.findAll().map(field => field.description)).should.eql([
      'Standard spacing for most use cases.',
      'More space between elements.',
      'Minimal spacing for dense layouts.',
    ])
    await spacing.read('labelOf', 'compact').should.equal('Compact')
    await LabelHarness.findAll()[2]!.click()
    await spacing.read('value').should.equal('compact')
    await a11yAudit()
  })
})
