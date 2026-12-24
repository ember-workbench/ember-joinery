import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { FieldHarness, TextareaHarness, the } from '@ember-joinery/test-support'
import TextareaRtl from 'docs-app/examples/textarea-rtl'

module('Example | textarea-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the label and text from the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><TextareaRtl /></DirectionProvider>
      </template>,
    )
    const field = new FieldHarness()
    const feedback = field.find(TextareaHarness)

    await feedback.read('label').should.equal('التعليقات')
    await field.read('description').should.equal('شاركنا أفكارك حول خدمتنا.')
    await the(feedback.control.rows).should.equal(4)
    await field.styleOf('labelElement', 'direction').should.equal('rtl')
    // the label starts at the right
    await the(Math.round((await field.boxOf('labelElement')).right)).should.equal(
      Math.round((await field.boxOf()).right),
    )
    await a11yAudit()
  })
})
