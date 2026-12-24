import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, KbdHarness, TooltipHarness, the } from '@ember-joinery/test-support'
import KbdTooltip from 'docs-app/examples/kbd-tooltip'

module('Example | kbd-tooltip', function (hooks) {
  setupRenderingTest(hooks)

  test('two joined buttons, each with a tooltip naming its keys', async function () {
    await render(<template><KbdTooltip /></template>)
    const [save, print] = new ButtonGroupHarness().buttons
    // Each button is inside its tooltip's root, which the group's rules reach through.
    // joined
    await save!.styleOf('element', 'border-top-right-radius').should.equal('0px')
    await print!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    await print!.styleOf('element', 'border-left-width').should.equal('0px')
    await save!.styleOf('element', 'border-top-left-radius').should.not.equal('0px')
    await print!.styleOf('element', 'border-top-right-radius').should.not.equal('0px')

    const [saveTip, printTip] = TooltipHarness.findAll()
    await saveTip!.hover()
    await saveTip!.read('text').should.equal('Save Changes S')
    await the(saveTip!.findAll(KbdHarness).map(kbd => kbd.label)).should.eql(['S'])
    await a11yAudit()

    await saveTip!.unhover()
    await printTip!.focus()
    await printTip!.read('isOpen').should.be.true()
    await printTip!.read('text').should.equal('Print Document Ctrl P')
    await the(printTip!.findAll(KbdHarness).map(kbd => kbd.label)).should.eql(['Ctrl', 'P'])
    await a11yAudit()
  })
})
