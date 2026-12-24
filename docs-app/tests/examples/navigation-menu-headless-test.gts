import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NavigationMenuHarness, the } from '@ember-joinery/test-support'
import NavigationMenuHeadless from 'docs-app/examples/navigation-menu-headless'

module('Example | navigation-menu-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the headless navigation menu: a viewport sized to the open content, and an indicator', async function () {
    await render(<template><NavigationMenuHeadless /></template>)
    const nav = new NavigationMenuHarness()
    await nav.read('triggerLabels').should.eql(['Learn', 'Overview'])
    await nav.read('listLinks').should.eql(['GitHub'])
    const learn = nav.item('Learn')
    await learn.open()
    await the(learn.links).should.eql(['Guides', 'Tutorials'])
    // as wide as the content (w-64)
    await the(nav.viewportSize!.width).should.equal(256)
    await nav.attributeOf('indicator', 'data-state').should.equal('visible')
    await a11yAudit()
    await nav.item('Overview').open()
    // then as wide as the next (w-80)
    await the(nav.viewportSize!.width).should.equal(320)
    await a11yAudit()
  })
})
