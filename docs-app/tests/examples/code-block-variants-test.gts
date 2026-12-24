import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { CODE_VARIANT_KEY } from '@ember-joinery/code-block'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockVariants from 'docs-app/examples/code-block-variants'

module('Example | code-block-variants', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  hooks.beforeEach(() => localStorage.removeItem(CODE_VARIANT_KEY))
  hooks.afterEach(() => localStorage.removeItem(CODE_VARIANT_KEY))

  test('the two blocks show Veneer first, and switch to stock Ember together', async function () {
    await render(<template><CodeBlockVariants /></template>)
    const first = new CodeBlockHarness('first')
    const second = new CodeBlockHarness('second')

    await first.read('variantLabels').should.eql(['Veneer', 'Stock Ember'])
    await first.read('selectedVariant').should.equal('veneer')
    await first.read('variantNote').should.equal('Veneer is not released yet.')
    await the(first.lines[1]!.text).should.equal('  <Tags @tags={{["ember" "ssr"]}} />')

    await first.selectVariant('stock')
    await second.read('selectedVariant').should.equal('stock')
    await second.read('variantNote').should.equal(null)
    await the(second.lines[1]!.text).should.equal('  <Tags @tags={{array "ember" "ssr"}} />')

    await second.copy()
    await the(clipboard.text).should.equal(second.code)
    await a11yAudit()
  })
})
