import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import ButtonRounded from 'docs-app/examples/button-rounded'

module('Example | button-rounded', function (hooks) {
  setupRenderingTest(hooks)

  test('a class rounds it fully, over the style', async function () {
    await render(<template><ButtonRounded /></template>)
    const button = new ButtonHarness()
    await button.classesOf().should.include('rounded-full')
    await button.read('label').should.equal('Submit')
    const radius = Number.parseFloat(await button.styleOf('element', 'border-top-left-radius'))
    // `rounded-full wins over the style's radius (${radius}px)`
    await the(radius > 1000).should.be.true()
    await a11yAudit()
  })
})
