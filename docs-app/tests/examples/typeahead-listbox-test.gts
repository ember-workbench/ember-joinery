import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { Button } from '@ember-joinery/ember'
import { ButtonHarness } from '@ember-joinery/test-support'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { RovingFocusGroupHarness, pressKey, tab, typeKeys } from '@ember-joinery/test-support'
import TypeaheadListbox from 'docs-app/examples/typeahead-listbox'

/** The listbox: a vertical roving focus group of options, with typeahead. */
class FruitListbox extends RovingFocusGroupHarness {
  static named = 'fruit'

  /** The chosen fruit, read from aria-selected. */
  get selected() {
    const option = this.items.find(item => item.getAttribute('aria-selected') === 'true')
    return option?.textContent?.trim() ?? null
  }

  /** Types the start of a fruit's name, as a user does in a listbox. */
  async type(text: string) {
    await typeKeys(text)
  }
}

module('Example | typeahead-listbox', function (hooks) {
  setupRenderingTest(hooks)

  test('typing moves to the fruit that starts with it', async function () {
    await render(
      <template>
        <Button @name="before">Before</Button>
        <TypeaheadListbox />
      </template>,
    )
    const listbox = new FruitListbox()
    await listbox.read('selected').should.equal('Banana')

    await new ButtonHarness('before').focus()
    await tab()
    // Tab enters on the chosen fruit
    await listbox.read('focused').should.equal('Banana')

    await listbox.type('bl')
    // "bl"
    await listbox.read('focused').should.equal('Blackberry')
    await listbox.type('u')
    // "blu"
    await listbox.read('focused').should.equal('Blueberry')

    await pressKey(' ')
    // Space during a search chooses nothing
    await listbox.read('selected').should.equal('Banana')
    await a11yAudit()
  })

  test('the arrows still move, and Enter chooses', async function () {
    await render(<template><TypeaheadListbox /></template>)
    const listbox = new FruitListbox()
    await listbox.focus('Cherry')
    await listbox.press('ArrowDown')
    await listbox.read('focused').should.equal('Grape')
    await listbox.press('Enter')
    await listbox.read('selected').should.equal('Grape')

    await listbox.type('a')
    // typing wraps round to the top
    await listbox.read('focused').should.equal('Apple')
    await listbox.type('a')
    // the same letter again moves on
    await listbox.read('focused').should.equal('Apricot')
    await a11yAudit()
  })
})
