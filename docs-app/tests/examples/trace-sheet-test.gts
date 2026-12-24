import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceLineHarness, the } from '@ember-joinery/test-support'
import TraceSheet from 'docs-app/examples/trace-sheet'
import { FilesSheet } from 'docs-app/tests/helpers/harnesses/examples/trace-sheet'

module('Example | trace-sheet', function (hooks) {
  setupRenderingTest(hooks)

  test('a row that opens a sheet listing the files read', async function () {
    await render(<template><TraceSheet /></template>)
    const line = new TraceLineHarness()
    await line.read('title').should.equal('Explored 4 files')
    const sheet = new FilesSheet()
    // the line sits in the sheet trigger
    await line.read('control').should.equal(sheet.trigger)
    // through the sheet's root
    await line.styleOf('control', 'display').should.equal('flex')
    // as wide as its line
    await the((await line.boxOf('control')).width).should.equal((await line.boxOf()).width)
    // rounded, for the focus ring
    await line.styleOf('control', 'border-radius').should.equal('8px')
    await line.click()
    await sheet.read('isOpen').should.be.true()
    await sheet.read('label').should.equal('Explored 4 files')
    await sheet.read('files').should.have.length(4)
    await a11yAudit()
  })
})
