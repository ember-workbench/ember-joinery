import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness, the } from '@ember-joinery/test-support'
import TabsDisabled from 'docs-app/examples/tabs-disabled'

module('Example | tabs-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('the disabled tab can not be selected or reached', async function () {
    await render(<template><TabsDisabled /></template>)
    const tabs = new TabsHarness()
    await tabs.read('isDisabled', 'settings').should.be.true()
    await tabs.read('label', 'settings').should.equal('Disabled')
    await the(await tabs.styleOf(tabs.trigger('settings'), 'opacity')).should.equal('0.5')

    await tabs.select('settings')
    await tabs.read('selected').should.equal('home')
    await tabs.focus('home')
    await tabs.press('ArrowRight')
    // the arrows pass it by
    await tabs.read('focused').should.equal('home')
    await a11yAudit()
  })
})
