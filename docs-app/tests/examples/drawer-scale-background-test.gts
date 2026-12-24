import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DrawerHarness, the } from '@ember-joinery/test-support'
import DrawerScaleBackground from 'docs-app/examples/drawer-scale-background'
import { Page } from 'docs-app/tests/helpers/harnesses/examples/drawer-scale-background'

module('Example | drawer-scale-background', function (hooks) {
  setupRenderingTest(hooks)

  test('the page behind scales back while it is open', async function () {
    await render(<template><DrawerScaleBackground /></template>)
    const page = new Page()
    const drawer = new DrawerHarness()
    const body = await page.read('bodyBackground')
    await drawer.open()
    const scale = await page.read('scale')
    // scaled back
    await the(scale > 0.9 && scale < 1).should.be.true()
    // with rounded corners
    await page.read('radius').should.equal('8px')
    // and the body left alone
    await page.read('bodyBackground').should.equal(body)
    await a11yAudit()

    await drawer.pressEscape()
    // as it was, once it closes
    await page.read('transform').should.equal('')
    await a11yAudit()
  })
})
