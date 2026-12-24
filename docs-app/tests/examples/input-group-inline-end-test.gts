import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupInlineEnd from 'docs-app/examples/input-group-inline-end'

module('Example | input-group-inline-end', function (hooks) {
  setupRenderingTest(hooks)

  test('an eye-off icon at the end of a labelled password input', async function () {
    await render(<template><InputGroupInlineEnd /></template>)
    const field = new FieldHarness()
    const group = field.find(InputGroupHarness)
    // the FieldLabel names the input
    await group.read('label').should.equal('Input')
    await field.read('description').should.equal('Icon positioned at the end.')
    await group.attributeOf('control', 'type').should.equal('password')
    await group.read('placeholder').should.equal('Enter password')
    await group.read('aligns').should.eql(['inline-end'])
    const icon = await group.boxOf(group.icons[0]!)
    const input = await group.boxOf('control')
    // the icon comes after the input
    await the(input.right <= icon.left).should.be.true()

    await group.typeIn('hunter2')
    await group.read('value').should.equal('hunter2')
    await a11yAudit()
  })
})
