import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockLineNumbers from 'docs-app/examples/code-block-line-numbers'

module('Example | code-block-line-numbers', function (hooks) {
  setupRenderingTest(hooks)

  test('a string split into numbered lines', async function () {
    await render(<template><CodeBlockLineNumbers /></template>)
    const block = new CodeBlockHarness()
    await block.read('isNumbered').should.be.true()
    await the(block.lines.map(line => line.number)).should.eql([1, 2, 3, 4, 5, 6, 7, 8])
    await the(block.lines[1]!.text).should.equal('  "name": "chat",')
    await a11yAudit()
  })
})
