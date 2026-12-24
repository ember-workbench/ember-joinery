import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LabelHarness, RadioGroupHarness, tab, the } from '@ember-joinery/test-support'
import RadioGroupDemo from 'docs-app/examples/radio-group-demo'

module('Example | radio-group-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three spacings, comfortable chosen; labels and arrow keys choose', async function () {
    await render(<template><RadioGroupDemo /></template>)
    const spacing = new RadioGroupHarness()
    const labels = LabelHarness.findAll()

    await spacing.read('options').should.eql(['default', 'comfortable', 'compact'])
    await spacing.read('value').should.equal('comfortable')
    await the(labels.map(label => label.text)).should.eql(['Default', 'Comfortable', 'Compact'])
    // each Label names its item
    await spacing.read('labelOf', 'compact').should.equal('Compact')

    await tab()
    // Tab lands on the choice
    await spacing.read('focused').should.equal('comfortable')
    await spacing.press('ArrowDown')
    // and the arrows move it
    await spacing.read('value').should.equal('compact')

    await labels[0]!.click()
    // a click on a label chooses its item
    await spacing.read('value').should.equal('default')
    await a11yAudit()
  })
})
