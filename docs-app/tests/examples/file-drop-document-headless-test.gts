import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  DocumentHarness,
  Harness,
  dragFilesAway,
  dragFilesOver,
  dropFiles,
  the,
} from '@ember-joinery/test-support'
import FileDropDocumentHeadless from 'docs-app/examples/file-drop-document-headless'

/** The example's own paragraph, which shows the drag. */
class PageDrop extends Harness {
  static override component = 'page-drop'

  get isDragging(): boolean {
    return this.element.hasAttribute('data-dragging')
  }

  get text(): string {
    return (this.element.textContent ?? '').replace(/\s+/g, ' ').trim()
  }
}

const clip = new File(['clip'], 'clip.webm', { type: 'video/webm' })

module('Example | file-drop-document-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a drag over the page shows on the block; a drop anywhere takes the file', async function () {
    await render(<template><FileDropDocumentHeadless /></template>)
    const page = new PageDrop()
    const { body } = new DocumentHarness()

    await page.read('isDragging').should.be.false()
    await page.read('text').should.equal('Dropped: nothing yet')

    // the page allows the drop
    await the(await dragFilesOver(body, [clip])).should.be.true()
    // page.isDragging
    await page.read('isDragging').should.be.true()
    await page.read('text').should.equal('Drop the file anywhere on the page')
    await page.styleOf('element', 'border-top-style').should.not.equal('none')
    await dragFilesAway(body, [clip])
    // dragged away again
    await page.read('isDragging').should.be.false()

    // the file doesn’t open in the tab
    await the(await dropFiles(body, [clip])).should.be.true()
    await page.read('isDragging').should.be.false()
    await page.read('text').should.equal('Dropped: clip.webm')
    await a11yAudit()
  })
})
