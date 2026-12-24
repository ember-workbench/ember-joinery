import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockShowMoreScroll from 'docs-app/examples/code-block-show-more-scroll'

module('Example | code-block-show-more-scroll', function (hooks) {
  setupRenderingTest(hooks)

  test('expanded, the cap rises and the content scrolls', async function () {
    await render(<template><CodeBlockShowMoreScroll /></template>)
    const block = new CodeBlockHarness()
    const toggle = block.find(ButtonHarness, { index: 1 })
    await block.styleOf('content', 'max-height').should.equal('256px')

    await toggle.click()
    await toggle.attributeOf('element', 'aria-expanded').should.equal('true')
    // max-h-96
    await block.styleOf('content', 'max-height').should.equal('384px')
    await block.styleOf('content', 'overflow-y').should.equal('auto')
    // and scrolls
    await the(block.content.scrollHeight > block.content.clientHeight).should.be.true()
    await a11yAudit()
  })
})
