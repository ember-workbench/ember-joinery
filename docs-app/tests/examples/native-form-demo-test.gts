import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import NativeFormDemo from 'docs-app/examples/native-form-demo'
import { ShownForm } from 'docs-app/tests/helpers/harnesses/examples/native-form-demo'

module('Example | native-form-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('every change hands over the whole form, shown as JSON', async function () {
    await render(<template><NativeFormDemo /></template>)
    const form = new ShownForm()

    await form.read('shown').should.eql({ firstName: 'Gwen' })
    await form.fillIn('firstName', 'Miles')
    await form.read('shown').should.eql({ firstName: 'Miles', universe: null })
    await form.choose('universe', '616')
    await form.read('shown').should.eql({ firstName: 'Miles', universe: '616' })
    await form.read('entries').should.eql({ firstName: 'Miles', universe: '616' })
    await a11yAudit()
  })
})
