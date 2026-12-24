import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import CodeBlockTypeset from 'docs-app/examples/code-block-typeset'
import { ArticleCodeBlock } from 'docs-app/tests/helpers/harnesses/examples/code-block-typeset'

module('Example | code-block-typeset', function (hooks) {
  setupRenderingTest(hooks)

  test('a block between the paragraphs of an article', async function () {
    await render(<template><CodeBlockTypeset /></template>)
    const block = new ArticleCodeBlock()
    await block.classesOf('article').should.include('typeset')
    await block.textOf('heading').should.equal('Stream a response')
    await block.tagNameOf('before').should.equal('p')
    await block.tagNameOf('after').should.equal('p')
    await block.read('title').should.equal('app/api/chat/route.ts')
    await block.read('isNumbered').should.be.true()
    await block.read('isHighlighted').should.be.true()
    await a11yAudit()
  })
})
