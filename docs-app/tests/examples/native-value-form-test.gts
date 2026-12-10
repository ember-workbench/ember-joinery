import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputHarness } from '@ember-joinery/test-support'
import NativeValueForm from 'docs-app/examples/native-value-form'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/native-value-form'

module('Example | native-value-form', function (hooks) {
  setupRenderingTest(hooks)

  test('an input of your own keeps its value, reports it, and resets with its form', async function () {
    await render(<template><NativeValueForm /></template>)
    const name = new InputHarness('name')
    const example = new Example()

    // from defaultValue
    await name.read('value').should.equal('Ada')
    // with Joinery's look
    await name.styleOf('element', 'height').should.equal('32px')

    await name.fillIn('Grace')
    // onValueChange told the parent
    await example.textOf('heard').should.equal('Grace')

    await new ButtonHarness('reset').click()
    // the reset puts the default back
    await name.read('value').should.equal('Ada')
    // and says so
    await example.textOf('heard').should.equal('Ada')
    await a11yAudit()
  })
})
