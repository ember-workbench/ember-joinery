import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToggleGroupHarness } from '@ember-joinery/test-support'
import ToggleGroupSizes from 'docs-app/examples/toggle-group-sizes'

module('Example | toggle-group-sizes', function (hooks) {
  setupRenderingTest(hooks)

  test('a small group and a default one', async function () {
    await render(<template><ToggleGroupSizes /></template>)
    const [small, normal] = ToggleGroupHarness.findAll()
    await small!.read('size').should.equal('sm')
    // no @size: each item is the default
    await normal!.read('size').should.be.null()
    await small!.styleOf(small!.item('top'), 'height').should.equal('28px')
    await normal!.styleOf(normal!.item('top'), 'height').should.equal('32px')
    await small!.read('value').should.eql(['top'])
    await small!.toggle('left')
    await small!.read('value').should.eql(['left'])
    // each group has its own value
    await normal!.read('value').should.eql(['top'])
    await a11yAudit()
  })
})
