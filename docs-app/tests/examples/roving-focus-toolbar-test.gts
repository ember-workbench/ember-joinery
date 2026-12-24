import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { Button } from '@ember-joinery/ember'
import { ButtonHarness } from '@ember-joinery/test-support'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { tab } from '@ember-joinery/test-support'
import RovingFocusToolbar from 'docs-app/examples/roving-focus-toolbar'
import { FormattingToolbar } from 'docs-app/tests/helpers/harnesses/examples/roving-focus-toolbar'

module('Example | roving-focus-toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('one tab stop, arrows between the buttons, and round from the ends', async function () {
    await render(
      <template>
        <Button @name="before">Before</Button>
        <RovingFocusToolbar />
      </template>,
    )
    const toolbar = new FormattingToolbar()
    await toolbar.read('ids').should.eql(['bold', 'italic', 'underline', 'start', 'center', 'end'])

    await new ButtonHarness('before').focus()
    await tab()
    // Tab enters on the first button
    await toolbar.read('focused').should.equal('bold')
    await toolbar.press('ArrowRight')
    await toolbar.read('focused').should.equal('italic')
    await toolbar.press('End')
    await toolbar.read('focused').should.equal('end')
    await toolbar.press('ArrowRight')
    // it loops
    await toolbar.read('focused').should.equal('bold')
    await toolbar.press('ArrowLeft')
    await toolbar.read('focused').should.equal('end')
    await toolbar.press('Home')
    await toolbar.read('focused').should.equal('bold')

    await toolbar.toggle('italic')
    await toolbar.read('isPressed', 'italic').should.be.true()
    // a click moves the tab stop too
    await toolbar.read('tabStop').should.equal('italic')
    await a11yAudit()
  })

  test('right to left, the arrows follow the reading direction', async function () {
    await render(
      <template>
        <div dir="rtl"><RovingFocusToolbar /></div>
      </template>,
    )
    const toolbar = new FormattingToolbar()
    await toolbar.focus('bold')
    await toolbar.press('ArrowLeft')
    // left is forward
    await toolbar.read('focused').should.equal('italic')
    await toolbar.press('ArrowRight')
    await toolbar.read('focused').should.equal('bold')
    await a11yAudit()
  })
})
