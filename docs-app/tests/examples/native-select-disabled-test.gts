import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeSelectHarness, the } from '@ember-joinery/test-support'
import NativeSelectDisabled from 'docs-app/examples/native-select-disabled'

module('Example | native-select-disabled', function (hooks) {
  setupRenderingTest(hooks)

  test('a disabled select, dimmed, that nobody can choose from', async function () {
    await render(<template><NativeSelectDisabled /></template>)
    const fruit = new NativeSelectHarness()

    await fruit.read('isDisabled').should.be.true()
    await fruit.styleOf('element', 'opacity').should.equal('0.5')
    const refused = await fruit.select('apple').then(
      () => false,
      () => true,
    )
    // a disabled select can’t be chosen from
    await the(refused).should.be.true()
    await fruit.read('selectedText').should.equal('Disabled')
    await a11yAudit()
  })
})
