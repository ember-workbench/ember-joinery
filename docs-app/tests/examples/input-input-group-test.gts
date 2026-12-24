import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputGroupHarness, LabelHarness, the } from '@ember-joinery/test-support'
import InputInputGroup from 'docs-app/examples/input-input-group'

module('Example | input-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a website URL input with an https:// prefix and an info icon', async function () {
    await render(<template><InputInputGroup /></template>)
    const field = new FieldHarness()
    const url = field.find(InputGroupHarness)
    // the FieldLabel names the input
    await url.read('label').should.equal('Website URL')
    await field.read('control').should.equal(url.control)
    await url.read('placeholder').should.equal('example.com')
    await url.read('aligns').should.eql(['inline-start', 'inline-end'])
    await url.read('texts').should.eql(['https://'])
    await url.read('icons').should.have.length(1)
    const input = await url.boxOf('control')
    // https:// first
    await the((await url.boxOf(url.addon('inline-start'))).right <= input.left).should.be.true()
    // the icon last
    await the(input.right <= (await url.boxOf(url.addon('inline-end'))).left).should.be.true()

    await field.find(LabelHarness).click()
    await url.read('isFocused').should.be.true()
    await url.typeIn('shadcn.com')
    await url.read('value').should.equal('shadcn.com')
    await a11yAudit()
  })
})
