import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import ButtonSize from 'docs-app/examples/button-size'

module('Example | button-size', function (hooks) {
  setupRenderingTest(hooks)

  test('each size, with its square icon size beside it', async function () {
    await render(<template><ButtonSize /></template>)
    const buttons = ButtonHarness.findAll()
    await the(buttons.map(button => button.size)).should.eql([
      'xs',
      'icon-xs',
      'sm',
      'icon-sm',
      'default',
      'icon',
      'lg',
      'icon-lg',
    ])
    await the(buttons.filter((_, index) => index % 2 === 0).map(button => button.label)).should.eql(
      ['Extra Small', 'Small', 'Default', 'Large'],
    )
    const heights = await Promise.all(buttons.map(button => button.styleOf('element', 'height')))
    await the(heights).should.eql(['24px', '24px', '28px', '28px', '32px', '32px', '36px', '36px'])
    // The small sizes round to min(var(--radius-md), …): 0.8 of the theme's 10px radius.
    const radii = await Promise.all(
      buttons.map(button => button.styleOf('element', 'border-top-left-radius')),
    )
    await the(radii).should.eql(['8px', '8px', '8px', '8px', '10px', '10px', '10px', '10px'])
    for (const icon of buttons.filter((_, index) => index % 2 === 1)) {
      await icon.read('label').should.equal('Submit')
      // `${icon.size} is square`
      await icon.styleOf('element', 'width').should.equal(await icon.styleOf('element', 'height'))
    }
    await a11yAudit()
  })
})
