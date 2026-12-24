import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ItemHarness, the } from '@ember-joinery/test-support'
import ItemSize from 'docs-app/examples/item-size'

module('Example | item-size', function (hooks) {
  setupRenderingTest(hooks)

  test('default, small and extra small', async function () {
    await render(<template><ItemSize /></template>)
    const items = ItemHarness.findAll()
    await the(items.map(item => item.size)).should.eql(['default', 'sm', 'xs'])
    await the(items.map(item => item.title)).should.eql([
      'Default Size',
      'Small Size',
      'Extra Small Size',
    ])
    const paddings = await Promise.all(items.map(item => item.styleOf('element', 'padding-top')))
    await the(paddings).should.eql(['10px', '10px', '8px'])
    // an extra small description is text-xs
    await items[2]!.styleOf(items[2]!.part('description'), 'font-size').should.equal('12px')
    await a11yAudit()
  })
})
