import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupCustom from 'docs-app/examples/input-group-custom'

module('Example | input-group-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('a textarea of its own, which grows, marked as the group’s control', async function (assert) {
    await render(<template><InputGroupCustom /></template>)
    const group = new InputGroupHarness()
    assert
      .dom(group.control)
      .hasTagName('textarea')
      .hasAttribute('data-slot', 'input-group-control')
    await group.read('placeholder').should.equal('Autoresize textarea...')
    const empty = (await group.boxOf('control')).height
    await group.fillIn('One\nTwo\nThree\nFour\nFive')
    // field-sizing-content
    await the((await group.boxOf('control')).height > empty).should.be.true()

    await group.focus()
    // its focus rings the group
    await the((await group.styleOf('element', 'box-shadow')).includes(' 3px')).should.be.true()
    await new ButtonHarness().read('label').should.equal('Submit')
    await a11yAudit()
  })
})
