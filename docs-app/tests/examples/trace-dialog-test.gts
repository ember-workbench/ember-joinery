import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DialogHarness, TraceHarness, TraceLineHarness, the } from '@ember-joinery/test-support'
import TraceDialog from 'docs-app/examples/trace-dialog'

module('Example | trace-dialog', function (hooks) {
  setupRenderingTest(hooks)

  test("a row that opens a dialog of results; the dialog's trigger is the tab stop", async function () {
    await render(<template><TraceDialog /></template>)
    const line = new TraceLineHarness()
    await line.read('title').should.equal('Searched the web for cache keys')
    const dialog = new DialogHarness()
    // the line sits in the dialog trigger
    await line.read('control').should.equal(dialog.trigger)
    // the trace lays out its row, through the dialog's root
    await dialog.styleOf('trigger', 'display').should.equal('flex')
    // as wide as its line
    await the((await dialog.boxOf('trigger')).width).should.equal((await line.boxOf()).width)
    // rounded, for the focus ring
    await dialog.styleOf('trigger', 'border-radius').should.equal('8px')
    await line.click()
    await dialog.read('isOpen').should.be.true()
    await dialog.read('label').should.equal('Searched the web for cache keys')
    const results = new TraceHarness({ within: dialog })
    await results.read('lines').should.have.length(3)
    await the(results.lines.every(result => result.opensInNewTab)).should.be.true()
    await a11yAudit()
    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    // focus returns to the row
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
