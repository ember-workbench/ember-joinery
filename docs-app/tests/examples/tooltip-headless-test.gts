import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import TooltipHeadless from 'docs-app/examples/tooltip-headless'
import { ArrowTooltip } from 'docs-app/tests/helpers/harnesses/examples/tooltip-headless'

module('Example | tooltip-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('the first tooltip waits for the provider’s delay; the next opens at once', async function () {
    await render(<template><TooltipHeadless /></template>)
    const [bold, italic] = ArrowTooltip.findAll()

    const started = performance.now()
    await bold!.hover()
    // the provider’s 400ms
    await the(performance.now() - started >= 390).should.be.true()
    await bold!.read('state').should.equal('delayed-open')
    await bold!.read('description').should.equal('Bold')
    await bold!.unhover()

    await italic!.hover()
    // moving along, at once
    await italic!.read('state').should.equal('instant-open')
    await italic!.classesOf('arrowSvg').should.include('fill-gray-900')
    await a11yAudit()
  })
})
