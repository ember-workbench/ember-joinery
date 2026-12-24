import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import SeparatorVertical from 'docs-app/examples/separator-vertical'

module('Example | separator-vertical', function (hooks) {
  setupRenderingTest(hooks)

  test('vertical lines the height of their row, between three links', async function () {
    await render(<template><SeparatorVertical /></template>)
    const separators = SeparatorHarness.findAll()
    await the(separators).should.have.length(2)
    for (const separator of separators) {
      await separator.read('orientation').should.equal('vertical')
      await separator.styleOf('element', 'width').should.equal('1px')
      // the h-5 row
      await separator.styleOf('element', 'height').should.equal('20px')
    }
    await a11yAudit()
  })
})
