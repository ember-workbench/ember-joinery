import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockDestructive from 'docs-app/examples/code-block-destructive'

module('Example | code-block-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('an error, in the destructive tone, wrapped', async function () {
    await render(<template><CodeBlockDestructive /></template>)
    const block = new CodeBlockHarness()
    await block.read('variant').should.equal('destructive')
    await block.read('title').should.equal('Error')
    await block.read('isWrapped').should.be.true()
    await the(block.lines[0]!.text.startsWith('TypeError')).should.be.true()
    // the title and the code share the destructive colour
    await block
      .styleOf('content', 'color')
      .should.equal(await block.styleOf(block.part('title'), 'color'))
    await a11yAudit()
  })
})
