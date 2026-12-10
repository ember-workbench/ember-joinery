import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import SpinnerCustom from 'docs-app/examples/spinner-custom'
import { StrokedSpinner } from 'docs-app/tests/helpers/harnesses/examples/spinner-custom'

module('Example | spinner-custom', function (hooks) {
  setupRenderingTest(hooks)

  test("a spinner that turns lucide's loader instead", async function () {
    await render(<template><SpinnerCustom /></template>)
    const spinner = new StrokedSpinner()
    await spinner.read('role').should.equal('status')
    await spinner.read('label').should.equal('Loading')
    // lucide's loader is eight strokes; the default loader-circle is one arc.
    await spinner.read('paths').should.have.length(8)
    await the(
      (await spinner.styleOf('element', 'animation-name')).includes('spin'),
    ).should.be.true()
    await spinner.styleOf('element', 'width').should.equal('16px')
    await a11yAudit()
  })
})
