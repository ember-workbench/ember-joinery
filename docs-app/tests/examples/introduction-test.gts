import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import Introduction from 'docs-app/examples/introduction'
import { ToggleButton } from 'docs-app/tests/helpers/harnesses/examples/introduction'

module('Example | introduction', function (hooks) {
  setupRenderingTest(hooks)

  test('pressing the toggle turns it on, and pressing it again turns it off', async function () {
    await render(<template><Introduction /></template>)
    const bold = new ToggleButton()

    await bold.textOf().should.equal('Bold')
    await bold.read('isPressed').should.be.false()

    await bold.press()
    await bold.read('isPressed').should.be.true()
    await bold.attributeOf('element', 'data-state').should.equal('on')

    await bold.press()
    await bold.read('isPressed').should.be.false()
    await bold.attributeOf('element', 'data-state').should.equal('off')

    await a11yAudit()
  })
})
