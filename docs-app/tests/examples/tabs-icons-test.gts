import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness, TabsHarness, the } from '@ember-joinery/test-support'
import TabsIcons from 'docs-app/examples/tabs-icons'

module('Example | tabs-icons', function (hooks) {
  setupRenderingTest(hooks)

  test('each tab has an icon before its label', async function () {
    await render(<template><TabsIcons /></template>)
    const tabs = new TabsHarness()
    await tabs.read('label', 'preview').should.equal('Preview')
    await tabs.read('label', 'code').should.equal('Code')
    const icons = tabs.findAll(IconHarness)
    await the(icons).should.have.length(2)
    await icons[0]!.read('isDecorative').should.be.true()
    // size-4
    await icons[0]!.styleOf('element', 'width').should.equal('16px')

    await tabs.select('code')
    await tabs.read('selected').should.equal('code')
    await a11yAudit()
  })
})
