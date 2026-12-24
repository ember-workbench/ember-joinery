import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { focus, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NavigationMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import NavigationMenuRtl from 'docs-app/examples/navigation-menu-rtl'

module('Example | navigation-menu-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left: ArrowLeft moves on, and contents slide the other way', async function () {
    await render(
      <template>
        <div dir="rtl"><NavigationMenuRtl /></div>
      </template>,
    )
    const nav = new NavigationMenuHarness()
    await nav.read('triggerLabels').should.eql(['البدء', 'المكونات'])
    await focus(nav.trigger('البدء'))
    await pressKey('ArrowLeft')
    await nav.read('focused').should.equal('المكونات')
    const start = nav.item('البدء')
    await start.open()
    await the(start.links).should.have.length(3)
    await a11yAudit()
    const components = nav.item('المكونات')
    await components.open()
    // from the left, where its trigger is
    await the(components.motion).should.equal('from-start')
    await the(components.links).should.have.length(6)
    await a11yAudit()
  })
})
