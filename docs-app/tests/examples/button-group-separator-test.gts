import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, the } from '@ember-joinery/test-support'
import ButtonGroupSeparator from 'docs-app/examples/button-group-separator'

module('Example | button-group-separator', function (hooks) {
  setupRenderingTest(hooks)

  test('copy and paste, divided by a line', async function () {
    await render(<template><ButtonGroupSeparator /></template>)
    const group = new ButtonGroupHarness()
    await the(group.buttons.map(button => [button.label, button.variant, button.size])).should.eql([
      ['Copy', 'secondary', 'sm'],
      ['Paste', 'secondary', 'sm'],
    ])
    const [line] = group.separators
    await group.attributeOf(line!, 'data-orientation').should.equal('vertical')
    await group.attributeOf(line!, 'role').should.equal('none')
    await group.styleOf(line!, 'width').should.equal('1px')
    await a11yAudit()
  })
})
