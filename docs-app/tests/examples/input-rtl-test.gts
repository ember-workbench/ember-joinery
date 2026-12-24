import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { FieldHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputRtl from 'docs-app/examples/input-rtl'

module('Example | input-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the label at the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><InputRtl /></DirectionProvider>
      </template>,
    )
    const field = new FieldHarness()
    const key = field.find(InputHarness)

    await key.read('label').should.equal('مفتاح API')
    await field.read('description').should.equal('مفتاح API الخاص بك مشفر ومخزن بأمان.')
    // the label starts at the right
    await the(Math.round((await field.boxOf('labelElement')).right)).should.equal(
      Math.round((await field.boxOf()).right),
    )
    await a11yAudit()
  })
})
