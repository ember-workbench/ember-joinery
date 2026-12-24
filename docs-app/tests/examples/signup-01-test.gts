import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import Signup01 from 'docs-app/examples/signup-01'
import { SignupCard } from 'docs-app/tests/helpers/harnesses/examples/signup-01'

module('Example | signup-01', function (hooks) {
  setupRenderingTest(hooks)

  test('a simple signup form: four fields, each described, and two ways to sign up', async function () {
    await render(<template><Signup01 /></template>)
    const card = new SignupCard()
    await card.read('title').should.equal('Create an account')
    await card
      .read('description')
      .should.equal('Enter your information below to create your account')

    const fields = [0, 1, 2, 3].map(index => card.field(index))
    await the(fields.map(field => [field.label, field.description])).should.eql([
      ['Full Name', ''],
      ['Email', "We'll use this to contact you. We will not share your email with anyone else."],
      ['Password', 'Must be at least 8 characters long.'],
      ['Confirm Password', 'Please confirm your password.'],
    ])
    // each label names its input, and each input is required
    await the(
      [card.name, card.email, card.password, card.confirm].map(input => [
        input.label,
        input.type,
        input.isRequired,
      ]),
    ).should.eql([
      ['Full Name', 'text', true],
      ['Email', 'email', true],
      ['Password', 'password', true],
      ['Confirm Password', 'password', true],
    ])
    await card.name.read('placeholder').should.equal('John Doe')
    await card.email.read('placeholder').should.equal('m@example.com')

    // four fields and the actions
    await card.fields.read('fields').should.have.length(5)
    const actions = card.field(4)
    await card.create.read('label').should.equal('Create Account')
    await card.create.attributeOf('element', 'type').should.equal('submit')
    await card.google.read('label').should.equal('Sign up with Google')
    await card.google.read('variant').should.equal('outline')
    // the buttons share the last field
    await card.read('actionsHoldGoogle').should.be.true()
    await actions.read('description').should.equal('Already have an account? Sign in')
    // in a field group of their own, inside the form's
    await card.read('actionsHaveOwnGroup').should.be.true()
    await a11yAudit()
  })

  test('the form takes every field before it submits', async function () {
    await render(<template><Signup01 /></template>)
    const card = new SignupCard()
    await card.read('isValid').should.be.false()
    await card.name.fillIn('Ada Lovelace')
    await card.email.fillIn('ada@example.com')
    await card.password.fillIn('analytical')
    // the confirmation is still empty
    await card.read('isValid').should.be.false()
    await card.confirm.fillIn('analytical')
    await card.read('isValid').should.be.true()
    await a11yAudit()
  })
})
