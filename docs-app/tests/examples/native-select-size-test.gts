import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NativeSelectHarness } from '@ember-joinery/test-support'
import NativeSelectSize from 'docs-app/examples/native-select-size'

module('Example | native-select-size', function (hooks) {
  setupRenderingTest(hooks)

  test('a small select beside a default one, each from its @defaultValue', async function () {
    await render(<template><NativeSelectSize /></template>)
    const small = new NativeSelectHarness('sm')
    const normal = new NativeSelectHarness('default')

    await small.read('size').should.equal('sm')
    await normal.read('size').should.equal('default')
    await small.styleOf('control', 'height').should.equal('28px')
    await normal.styleOf('control', 'height').should.equal('32px')

    await small.read('selectedText').should.equal('This week')
    await small.select('month')
    // each keeps its own value
    await small.read('value').should.equal('month')
    await normal.read('value').should.equal('week')
    await a11yAudit()
  })
})
