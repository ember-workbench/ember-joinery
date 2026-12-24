import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import HeadStylesheet from 'docs-app/examples/head-stylesheet'
import { ContrastHarness, Page } from 'docs-app/tests/helpers/harnesses/examples/head-stylesheet'

module('Example | head-stylesheet', function (hooks) {
  setupRenderingTest(hooks)

  test('the stylesheet is in <head> while it is wanted', async function () {
    await render(<template><HeadStylesheet /></template>)
    const contrast = new ContrastHarness()
    const page = new Page()
    await contrast.read('isOn').should.be.false()
    await page.locate('stylesheet').should.be.absent()
    await contrast.read('outlined').should.be.false()

    await contrast.toggle()
    await contrast.read('isOn').should.be.true()
    // in <head>
    await page.locate('stylesheet').should.not.be.absent()
    // and styling the page
    await contrast.read('outlined').should.be.true()

    await contrast.toggle()
    // gone again
    await page.locate('stylesheet').should.be.absent()
    await contrast.read('outlined').should.be.false()
    await a11yAudit()
  })
})
