import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, FieldSetHarness, InputHarness, the } from '@ember-joinery/test-support'
import FieldInput from 'docs-app/examples/field-input'

module('Example | field-input', function (hooks) {
  setupRenderingTest(hooks)

  test('a username and a password, each with its help text', async function () {
    await render(<template><FieldInput /></template>)
    const [username, password] = new FieldSetHarness().fields

    await username!.read('label').should.equal('Username')
    await username!.read('description').should.equal('Choose a unique username for your account.')
    await password!.read('label').should.equal('Password')
    await password!.read('description').should.equal('Must be at least 8 characters long.')

    const name = username!.find(InputHarness)
    // the field label names its input
    await name.read('label').should.equal('Username')
    await name.read('placeholder').should.equal('Max Leiter')
    await name.fillIn('maxleiter')
    await name.read('value').should.equal('maxleiter')
    await password!.find(InputHarness).read('type').should.equal('password')
    await password!.read('control').should.equal(password!.find(InputHarness).element)
    await a11yAudit()
  })

  test('the description sits under its input in the first field, above it in the second', async function () {
    await render(<template><FieldInput /></template>)
    const [username, password] = FieldHarness.findAll()
    const below = async (field: FieldHarness) => {
      const description = await field.boxOf(field.part('description'))
      const input = await field.find(InputHarness).boxOf()
      return description.top > input.top
    }
    await the(await below(username!)).should.be.true()
    await the(await below(password!)).should.be.false()
    await a11yAudit()
  })
})
