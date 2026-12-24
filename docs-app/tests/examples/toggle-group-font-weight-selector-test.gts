import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness, ToggleGroupHarness, the } from '@ember-joinery/test-support'
import ToggleGroupFontWeightSelector from 'docs-app/examples/toggle-group-font-weight-selector'

/**
 * The audit, but for two of upstream's colours: the pressed item's caption and the description's
 * `<code>` are `--muted-foreground` on `--muted` (about 4.3:1), under the 4.5:1 WCAG AA asks of
 * small text (see the Toggle Group page's Accessibility notes). Everything else is audited.
 */
const BUT_MUTED_ON_MUTED = {
  include: [['#ember-testing-container']],
  exclude: [
    ['[data-slot="toggle-group-item"][data-state="on"] .text-muted-foreground'],
    ['[data-slot="field-description"] code'],
  ],
}

module('Example | toggle-group-font-weight-selector', function (hooks) {
  setupRenderingTest(hooks)

  test('four weights in a field, one at a time, which the description names', async function () {
    await render(<template><ToggleGroupFontWeightSelector /></template>)
    const field = new FieldHarness()
    const weight = field.find(ToggleGroupHarness)

    await field.read('label').should.equal('Font Weight')
    await weight.attributeOf('element', 'aria-labelledby').should.equal(field.labelElement!.id)
    await weight.read('itemValues').should.eql(['light', 'normal', 'medium', 'bold'])
    await weight.read('value').should.eql(['normal'])
    await weight.read('variant').should.equal('outline')
    await weight.read('size').should.equal('lg')
    await weight.read('spacing').should.equal(2)
    await field.read('description').should.equal('Use font-normal to set the font weight.')
    // each item size-16
    await the(weight.item('bold').offsetWidth).should.equal(64)

    await weight.toggle('bold')
    await weight.read('value').should.eql(['bold'])
    await field.read('description').should.equal('Use font-bold to set the font weight.')

    await weight.focus('bold')
    await weight.press('ArrowLeft')
    // the arrows move between the weights
    await weight.read('focused').should.equal('medium')
    await weight.toggle('medium')
    // one weight at a time
    await weight.read('value').should.eql(['medium'])
    await field.read('description').should.equal('Use font-medium to set the font weight.')
    await a11yAudit(BUT_MUTED_ON_MUTED)
  })
})
