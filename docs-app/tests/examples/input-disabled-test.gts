import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, InputHarness } from '@ember-joinery/test-support'
import InputDisabled from 'docs-app/examples/input-disabled'

module('Example | input-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled email input, its field dimmed', async function () {
    await render(<template><InputDisabled /></template>)
    const field = new FieldHarness()
    const email = field.find(InputHarness)

    await email.read('isDisabled').should.be.true()
    await field.read('isDisabled').should.be.true()
    await field.styleOf('labelElement', 'opacity').should.equal('0.5')
    await field.read('description').should.equal('This field is currently disabled.')
    await a11yAudit()
  })
})
