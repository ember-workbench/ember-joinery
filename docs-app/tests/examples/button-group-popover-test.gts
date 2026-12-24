import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, PopoverHarness, TextareaHarness } from '@ember-joinery/test-support'
import ButtonGroupPopover from 'docs-app/examples/button-group-popover'

module('Example | button-group-popover', function (hooks) {
  setupRenderingTest(hooks)

  test('Copilot, and a popover to describe a task in', async function () {
    await render(<template><ButtonGroupPopover /></template>)
    const [copilot, open] = new ButtonGroupHarness().buttons
    await copilot!.read('label').should.equal('Copilot')
    // joined
    await copilot!.styleOf('element', 'border-top-right-radius').should.equal('0px')
    await open!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await open!.styleOf('element', 'border-left-width').should.equal('0px')

    const popover = new PopoverHarness()
    await popover.read('trigger').should.equal(open!.element)
    await popover.open()
    await popover.read('isOpen').should.be.true()
    await popover.read('label').should.equal('Start a new task with Copilot')
    await popover.read('description').should.equal('Describe your task in natural language.')
    const task = new TextareaHarness()
    await task.read('label').should.equal('Task Description')
    await task.fillIn('Fix the flaky test')
    await task.read('value').should.equal('Fix the flaky test')
    await a11yAudit()
  })
})
