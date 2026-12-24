import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, Harness } from '@ember-joinery/test-support'
import ButtonAsChild from 'docs-app/examples/button-aschild'

/** The rendered example as a whole. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }
}

module('Example | button-aschild', function (hooks) {
  setupRenderingTest(hooks)

  test('a link that looks like a button', async function () {
    await render(<template><ButtonAsChild /></template>)
    const login = new ButtonHarness()
    await login.tagNameOf().should.equal('a')
    await login.attributeOf('element', 'href').should.equal('/login')
    await login.read('label').should.equal('Login')
    // the link and nothing else
    await new Example().textOf().should.equal('Login')
    await login.read('variant').should.equal('default')
    // styled as a button
    await login.styleOf('element', 'display').should.equal('inline-flex')
    await a11yAudit()
  })
})
