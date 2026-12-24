import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, TextareaHarness } from '@ember-joinery/test-support'
import TextareaDisabled from 'docs-app/examples/textarea-disabled'

module('Example | textarea-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled textarea in a field shown disabled', async function () {
    await render(<template><TextareaDisabled /></template>)
    const field = new FieldHarness()
    const message = field.find(TextareaHarness)

    await message.read('isDisabled').should.be.true()
    await field.read('isDisabled').should.be.true()
    await field.styleOf('labelElement', 'opacity').should.equal('0.5')
    await message.read('label').should.equal('Message')
    await a11yAudit()
  })
})
