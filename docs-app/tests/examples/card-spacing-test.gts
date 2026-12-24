import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  CardHarness,
  InputHarness,
  ToggleGroupHarness,
  child,
  the,
} from '@ember-joinery/test-support'
import CardSpacing from 'docs-app/examples/card-spacing'

/** The login card: a page object, with its fields and buttons declared. */
class LoginCard extends CardHarness {
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare password: InputHarness
  @child(ButtonHarness, { index: 1 }) declare login: ButtonHarness

  /** The inset of the card's parts, and the gap between them: `--card-spacing`. */
  get spacing(): string {
    return getComputedStyle(this.header).paddingInlineStart
  }
}

module('Example | card-spacing', function (hooks) {
  setupRenderingTest(hooks)

  test('a toggle group sets the card spacing, and one option is always chosen', async function () {
    await render(<template><CardSpacing /></template>)
    const spacing = new ToggleGroupHarness()
    const card = new LoginCard()

    await spacing.read('type').should.equal('single')
    await spacing.read('variant').should.equal('outline')
    await spacing.read('size').should.equal('sm')
    await spacing.read('itemValues').should.eql(['4', '5', '6', '8'])
    // each option is named by its text
    await the(spacing.itemValues.map(value => spacing.label(value))).should.eql([
      '16px',
      '20px',
      '24px',
      '32px',
    ])
    await spacing.read('value').should.eql(['4'])
    await card.read('spacing').should.equal('16px')
    await card.styleOf('element', 'padding-top').should.equal('16px')

    await spacing.toggle('8')
    await spacing.read('value').should.eql(['8'])
    // the class on the card sets --card-spacing
    await card.read('spacing').should.equal('32px')
    await card.styleOf('element', 'row-gap').should.equal('32px')

    await spacing.toggle('5')
    await card.read('spacing').should.equal('20px')

    await spacing.toggle('5')
    // pressing the chosen one again keeps it
    await spacing.read('value').should.eql(['5'])
    await card.read('spacing').should.equal('20px')

    await card.read('title').should.equal('Login to your account')
    await card.email.read('label').should.equal('Email')
    await card.password.read('label').should.equal('Password')
    await card.login.read('label').should.equal('Login')
    await a11yAudit()
  })
})
