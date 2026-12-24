import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BubbleHarness, ButtonHarness, PopoverHarness, the } from '@ember-joinery/test-support'
import BubblePopover from 'docs-app/examples/bubble-popover'

/** The audits, but for the destructive bubble's text (see bubble-variants-test.gts). */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_DESTRUCTIVE_TEXT = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="bubble"][data-variant="destructive"] > [data-slot="bubble-content"]']],
}

module('Example | bubble-popover', function (hooks) {
  setupRenderingTest(hooks)

  test("a failed command's bubble opens the full error in a popover", async function () {
    await render(<template><BubblePopover /></template>)
    const [, failed] = BubbleHarness.findAll()
    await failed!.read('variant').should.equal('destructive')
    await failed!.read('text').should.equal('Failed to run the command.')

    const details = failed!.find(ButtonHarness)
    await details.read('label').should.equal('Show error details')
    const popover = new PopoverHarness()
    await popover.read('isOpen').should.be.false()

    await details.click()
    await popover.read('isOpen').should.be.true()
    await popover.read('title').should.equal('Command failed with exit code 1')
    await popover
      .read('description')
      .should.equal('ENOENT: no such file or directory, open pnpm-lock.yaml')
    await the(details.element.getAttribute('aria-expanded')).should.equal('true')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_DESTRUCTIVE_TEXT, { runOnly: ['color-contrast'] })

    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()
    // focus is back on the button
    await details.read('isFocused').should.be.true()
  })
})
