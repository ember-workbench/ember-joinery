import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ComboboxHarness } from '@ember-joinery/test-support'
import ComboboxClear from 'docs-app/examples/combobox-clear'

/** The combobox, with a check that its chevron shows. */
class ClearableCombobox extends ComboboxHarness {
  /** Whether the trigger (the chevron) takes up space on the page. */
  get isChevronVisible(): boolean {
    const chevron = this.trigger
    return Boolean(
      chevron?.offsetWidth || chevron?.offsetHeight || chevron?.getClientRects().length,
    )
  }
}

module('Example | combobox-clear', function (hooks) {
  setupRenderingTest(hooks)

  test('the clear button empties it, and gives the chevron back its place', async function () {
    await render(<template><ComboboxClear /></template>)
    const combobox = new ClearableCombobox()
    await combobox.read('inputValue').should.equal('Next.js')
    await combobox.attributeOf('clearButton', 'aria-label').should.equal('Clear')
    // the chevron hides while there is something to clear
    await combobox.read('isChevronVisible').should.be.false()
    await a11yAudit()

    await combobox.clear()
    await combobox.read('inputValue').should.equal('')
    await combobox.read('clearButton').should.be.null()
    await combobox.read('isChevronVisible').should.be.true()
    // focus stays in the input
    await combobox.read('isFocused').should.be.true()
    await a11yAudit()
  })
})
