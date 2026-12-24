import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, IconHarness, ItemHarness } from '@ember-joinery/test-support'
import ItemIcon from 'docs-app/examples/item-icon'

module('Example | item-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('an alert with an icon and a review button', async function () {
    await render(<template><ItemIcon /></template>)
    const item = new ItemHarness()
    await item.read('title').should.equal('Security Alert')
    await item.read('description').should.equal('New login detected from unknown device.')
    await item.read('mediaVariant').should.equal('icon')
    const icon = item.find(IconHarness)
    await icon.read('isDecorative').should.be.true()
    // size-4 in icon media
    await icon.styleOf('element', 'width').should.equal('16px')
    await item.find(ButtonHarness).read('label').should.equal('Review')
    await a11yAudit()
  })
})
