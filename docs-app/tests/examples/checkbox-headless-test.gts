import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness } from '@ember-joinery/test-support'
import CheckboxHeadless from 'docs-app/examples/checkbox-headless'

module('Example | checkbox-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a checkbox with styles of its own, whose mark shows while checked', async function () {
    await render(<template><CheckboxHeadless /></template>)
    const terms = new CheckboxHarness()

    await terms.read('label').should.equal('Accept terms and conditions')
    // no styled part
    await terms.attributeOf('element', 'data-slot').should.be.null()
    await terms.read('indicator').should.be.null()
    // its own size-5
    await terms.styleOf('element', 'width').should.equal('20px')

    await terms.toggle()
    await terms.read('isChecked').should.be.true()
    await terms.textOf('indicator').should.equal('✓')
    await a11yAudit()
  })
})
