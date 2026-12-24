import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DocumentFileDropHarness, Harness } from '@ember-joinery/test-support'
import FileDropDocument from 'docs-app/examples/file-drop-document'

/** The test's root element. */
class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }
}

const clip = new File(['clip'], 'clip.webm', { type: 'video/webm' })

module('Example | file-drop-document', function (hooks) {
  setupRenderingTest(hooks)

  test('dragging over the page shows the overlay; a drop anywhere takes the file', async function () {
    await render(<template><FileDropDocument /></template>)
    const page = new DocumentFileDropHarness()

    await page.read('isShown').should.be.false()
    // the page allows the drop
    await page.drag([clip]).should.be.true()
    await page.read('isShown').should.be.true()
    await page.read('text').should.equal('Drop the file anywhere on the page')
    await a11yAudit()

    // and keeps the file from opening in the tab
    await page.drop([clip]).should.be.true()
    await page.read('isShown').should.be.false()
    await new Page().textOf().should.include('Dropped: clip.webm')
    await a11yAudit()
  })
})
