import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupInlineStart from 'docs-app/examples/input-group-inline-start'

module('Example | input-group-inline-start', function (hooks) {
  setupRenderingTest(hooks)

  test('a search icon at the start of a labelled input', async function () {
    await render(<template><InputGroupInlineStart /></template>)
    const field = new FieldHarness()
    const group = field.find(InputGroupHarness)
    // the FieldLabel names the input
    await group.read('label').should.equal('Input')
    await field.read('description').should.equal('Icon positioned at the start.')
    await group.read('placeholder').should.equal('Search...')
    await group.read('aligns').should.eql(['inline-start'])
    const icon = await group.boxOf(group.icons[0]!)
    const input = await group.boxOf('control')
    // the icon comes before the input
    await the(icon.right <= input.left).should.be.true()
    // max-w-sm
    await field.styleOf('element', 'max-width').should.equal('384px')

    await group.fillIn('shadcn')
    await group.read('value').should.equal('shadcn')
    await a11yAudit()
  })
})
