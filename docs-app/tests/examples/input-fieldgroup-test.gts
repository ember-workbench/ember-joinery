import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, FieldGroupHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputFieldgroup from 'docs-app/examples/input-fieldgroup'

module('Example | input-fieldgroup', function (hooks) {
  setupRenderingTest(hooks)

  test('a name and an email, then Reset and Submit side by side', async function () {
    await render(<template><InputFieldgroup /></template>)
    const group = new FieldGroupHarness()
    const [name, email, actions] = group.fields

    await name!.read('label').should.equal('Name')
    await email!.find(InputHarness).read('type').should.equal('email')
    await email!.read('description').should.equal("We'll send updates to this address.")
    await actions!.read('orientation').should.equal('horizontal')
    await the(
      actions!.findAll(ButtonHarness).map(button => [button.text, button.variant]),
    ).should.eql([
      ['Reset', 'outline'],
      ['Submit', 'default'],
    ])
    await name!.find(InputHarness).fillIn('Ada')
    await name!.find(InputHarness).read('value').should.equal('Ada')
    await a11yAudit()
  })
})
