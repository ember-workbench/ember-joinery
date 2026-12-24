import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, ButtonHarness, CardHarness, the } from '@ember-joinery/test-support'
import ThemingScopedTokens from 'docs-app/examples/theming-scoped-tokens'

module('Example | theming-scoped-tokens', function (hooks) {
  setupRenderingTest(hooks)

  test('tokens set on one card reach every component inside it, and no further', async function () {
    await render(<template><ThemingScopedTokens /></template>)
    const [plain, blue] = CardHarness.findAll()
    await plain!.read('title').should.equal('Default')
    await blue!.read('title').should.equal('Blue')

    const blueSave = blue!.find(ButtonHarness)
    const plainSave = plain!.find(ButtonHarness)
    // its --primary
    await blueSave.styleOf('element', 'background-color').should.equal('oklch(0.488 0.243 264.376)')
    const bluePrimary = await blueSave.styleOf('element', 'background-color')
    await plainSave.styleOf('element', 'background-color').should.not.equal(bluePrimary)
    // the badge takes it too
    await blue!
      .find(BadgeHarness)
      .styleOf('element', 'background-color')
      .should.equal('oklch(0.488 0.243 264.376)')

    const blueRadius = parseFloat(await blue!.styleOf('element', 'border-top-left-radius'))
    const plainRadius = parseFloat(await plain!.styleOf('element', 'border-top-left-radius'))
    // and its --radius rounds it more
    await the(blueRadius > plainRadius).should.be.true()
    await a11yAudit()
  })
})
