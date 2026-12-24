import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockShowMore from 'docs-app/examples/code-block-show-more'

module('Example | code-block-show-more', function (hooks) {
  setupRenderingTest(hooks)

  test('capped until Show more expands it', async function () {
    await render(<template><CodeBlockShowMore /></template>)
    const block = new CodeBlockHarness()
    const toggle = block.find(ButtonHarness, { index: 1 })

    await toggle.read('text').should.equal('Show more')
    await toggle.attributeOf('element', 'aria-expanded').should.equal('false')
    await toggle.attributeOf('element', 'aria-controls').should.equal(block.content.id)
    // in the footer
    await the(block.footer!.contains(toggle.element)).should.be.true()
    // max-h-64
    await block.styleOf('content', 'max-height').should.equal('256px')
    await block.styleOf('content', 'overflow-y').should.equal('hidden')

    await toggle.click()
    await toggle.read('text').should.equal('Show less')
    await toggle.attributeOf('element', 'aria-expanded').should.equal('true')
    // all of it shows
    await block.styleOf('content', 'max-height').should.equal('none')
    await block.read('lines').should.have.length(34)
    await a11yAudit()
  })
})
