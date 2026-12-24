import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, EmptyHarness } from '@ember-joinery/test-support'
import EmptyOutline from 'docs-app/examples/empty-outline'

module('Example | empty-outline', function (hooks) {
  setupRenderingTest(hooks)

  test('a dashed outline, from the border class', async function () {
    await render(<template><EmptyOutline /></template>)
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('Cloud Storage Empty')
    // border
    await empty.styleOf('element', 'border-top-width').should.equal('1px')
    // border-dashed
    await empty.styleOf('element', 'border-top-style').should.equal('dashed')
    const upload = empty.find(ButtonHarness)
    await upload.read('label').should.equal('Upload Files')
    await upload.read('variant').should.equal('outline')
    await upload.read('size').should.equal('sm')
    await a11yAudit()
  })
})
