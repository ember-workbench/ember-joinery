import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeSelect } from '@ember-joinery/ember'
import { NativeSelectHarness } from '@ember-joinery/test-support'
import NativeSelectInvalid from 'docs-app/examples/native-select-invalid'

module('Example | native-select-invalid', function (hooks) {
  setupRenderingTest(hooks)

  test('a select marked invalid, with the destructive border and ring', async function () {
    await render(
      <template>
        <NativeSelectInvalid />
        <NativeSelect @name="valid" aria-label="Valid" as |s|>
          <s.Option @value="">For comparison</s.Option>
        </NativeSelect>
      </template>,
    )
    const [fruit] = NativeSelectHarness.findAll()
    const valid = new NativeSelectHarness('valid')
    // aria-invalid="true"
    await fruit!.read('isInvalid').should.be.true()
    await valid.read('isInvalid').should.be.false()
    const validBorder = await valid.styleOf('control', 'border-top-color')
    const validRing = await valid.styleOf('control', 'box-shadow')
    // its border
    await fruit!.styleOf('control', 'border-top-color').should.not.equal(validBorder)
    // and its ring
    await fruit!.styleOf('control', 'box-shadow').should.not.equal(validRing)

    await fruit!.select('banana')
    // it still works
    await fruit!.read('value').should.equal('banana')
    await a11yAudit()
  })
})
