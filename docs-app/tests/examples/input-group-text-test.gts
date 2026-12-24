import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupTextExample from 'docs-app/examples/input-group-text'

module('Example | input-group-text', function (hooks) {
  setupRenderingTest(hooks)

  test('text before and after the input, and below a textarea', async function () {
    await render(<template><InputGroupTextExample /></template>)
    const [price, url, username, message] = InputGroupHarness.findAll()
    await price!.read('texts').should.eql(['$', 'USD'])
    await url!.read('texts').should.eql(['https://', '.com'])
    // pl-0.5!: the domain starts right after https://
    await url!.styleOf('control', 'padding-left').should.equal('2px')
    await username!.read('texts').should.eql(['@company.com'])
    await the(message!.control.tagName).should.equal('TEXTAREA')
    await message!.read('texts').should.eql(['120 characters left'])
    // text-xs
    await the(await message!.styleOf(message!.part('text'), 'font-size')).should.equal('12px')
    await url!.fillIn('shadcn')
    await url!.read('value').should.equal('shadcn')
    await a11yAudit()
  })
})
