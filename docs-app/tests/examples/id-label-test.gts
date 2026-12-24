import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, the } from '@ember-joinery/test-support'
import IdLabel from 'docs-app/examples/id-label'

/** The example's field. Its parts are found by `data-test-jn-part`, never by their ids. */
class EmailFieldHarness extends Harness {
  static component = 'email-field'

  get input() {
    return this.part<HTMLInputElement>('input')
  }

  get label() {
    return this.part<HTMLLabelElement>('label')
  }

  get hint() {
    return this.part('hint')
  }
}

module('Example | id-label', function (hooks) {
  setupRenderingTest(hooks)

  test('the ids tie the label and the hint to the input', async function () {
    await render(<template><IdLabel /></template>)
    const field = new EmailFieldHarness()

    // the label names the input
    await the(field.input.labels?.[0]).should.equal(field.label)
    await field.attributeOf('input', 'aria-describedby').should.equal(field.hint.id)
    // two different ids
    await the(field.input.id).should.not.equal(field.hint.id)
    await a11yAudit()
  })
})
