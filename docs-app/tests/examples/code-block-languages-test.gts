import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import CodeBlockLanguages from 'docs-app/examples/code-block-languages'

module('Example | code-block-languages', function (hooks) {
  setupRenderingTest(hooks)

  test('CSS and Python highlighted, and a language not in the list as plain text', async function () {
    await render(<template><CodeBlockLanguages /></template>)
    const [css, python, text] = CodeBlockHarness.findAll()
    await the([css!.title, python!.title, text!.title]).should.eql([
      'app/globals.css',
      'main.py',
      'notes.txt',
    ])
    // css loaded on first use
    await css!.read('isHighlighted').should.be.true()
    await python!.read('isHighlighted').should.be.true()
    await text!.read('isHighlighted').should.be.false()
    await text!
      .read('code')
      .should.equal('A language that is not in the list renders as plain text.')
    await a11yAudit()
  })
})
