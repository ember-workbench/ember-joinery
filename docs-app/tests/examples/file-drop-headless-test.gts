import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileDropHarness, tab } from '@ember-joinery/test-support'
import FileDropHeadless from 'docs-app/examples/file-drop-headless'

/** The zone, with the element around it that says which files were picked. */
class ImageDrop extends FileDropHarness {
  get wrapper(): HTMLElement | null {
    return this.element.parentElement
  }
}

const cat = new File(['cat'], 'cat.png', { type: 'image/png' })

module('Example | file-drop-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a dashed zone of its own, reached by Tab, that takes images', async function () {
    await render(<template><FileDropHeadless /></template>)
    const zone = new ImageDrop()

    await zone.read('text').should.equal('Drop images here, or click to choose')
    await tab()
    // Tab reaches its hidden input
    await zone.read('isFocused').should.be.true()
    await zone.drag([cat])
    await zone.read('isDragging').should.be.true()
    await zone.styleOf('element', 'border-top-style').should.equal('solid')
    await zone.drop([cat])
    await zone.textOf('wrapper').should.include('Picked: cat.png')
    await a11yAudit()
  })
})
