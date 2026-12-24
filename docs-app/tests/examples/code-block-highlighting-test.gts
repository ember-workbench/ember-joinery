import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockHighlighting from 'docs-app/examples/code-block-highlighting'

module('Example | code-block-highlighting', function (hooks) {
  setupRenderingTest(hooks)

  test('a tool result as highlighted JSON', async function () {
    await render(<template><CodeBlockHighlighting /></template>)
    const block = new CodeBlockHarness()
    await block.read('title').should.equal('getWeather output')
    await block.read('isHighlighted').should.be.true()
    const tokens = block.tokens(1)
    const key = tokens.find(token => token.text.includes('location'))!
    const value = tokens.find(token => token.text.includes('San Francisco'))!
    // keys and strings take different colours
    await the(key.color).should.not.equal(value.color)
    await the(block.lines[2]!.text).should.equal('  "temperature": 18,')
    await a11yAudit()
  })
})
