import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ShadowedHarness } from '@ember-joinery/test-support'
import ShadowedDemo from 'docs-app/examples/shadowed-demo'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/shadowed-demo'

module('Example | shadowed-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the page’s style skews the paragraph outside, not the one in the shadow root', async function () {
    await render(<template><ShadowedDemo /></template>)
    const example = new Example()
    const shadowed = new ShadowedHarness()
    const inside = shadowed.query('p.shadow-demo')

    await example.textOf('outside').should.include('affected by the global styles')
    // skewed
    await example.styleOf('outside', 'transform').should.not.equal('none')
    await shadowed.textOf(inside).should.include('not affected')
    // not skewed
    await shadowed.styleOf(inside, 'transform').should.equal('none')
    await a11yAudit()
  })
})
