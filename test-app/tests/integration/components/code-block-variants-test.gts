import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled, tab } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { CODE_VARIANT_KEY, CodeBlock } from '@ember-joinery/code-block'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'

const STOCK = '<Tags @tags={{array "ember" "ssr"}} />'
const VENEER = '<Tags @tags={{["ember" "ssr"]}} />'

const variants = [
  {
    name: 'veneer',
    label: 'Veneer',
    code: VENEER,
    lang: 'handlebars',
    note: 'Veneer is not released yet.',
  },
  { name: 'stock', label: 'Stock Ember', code: STOCK, lang: 'handlebars' },
]

const same = [
  { name: 'veneer', label: 'Veneer', code: '<Foo />', note: 'No change on Veneer.' },
  { name: 'stock', label: 'Stock Ember', code: '<Foo />' },
]

/** Sets the saved choice as another tab does: the storage, then a `storage` event. */
async function chooseInAnotherTab(value: string): Promise<void> {
  localStorage.setItem(CODE_VARIANT_KEY, value)
  window.dispatchEvent(new StorageEvent('storage', { key: CODE_VARIANT_KEY, newValue: value }))
  await settled()
}

module('Integration | components | code-block | variants', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  hooks.beforeEach(() => localStorage.removeItem(CODE_VARIANT_KEY))
  hooks.afterEach(() => localStorage.removeItem(CODE_VARIANT_KEY))

  test('the key is the one that all ember-workbench.dev sites share', async function () {
    await the(CODE_VARIANT_KEY).should.equal('workbench:code-variant')
  })

  test('it shows the first variant, its note, and a toggle with a radio for each', async function () {
    await render(<template><CodeBlock @name="sample" @variants={{variants}} /></template>)
    const block = new CodeBlockHarness('sample')

    await block.read('variantNames').should.eql(['veneer', 'stock'])
    await block.read('variantLabels').should.eql(['Veneer', 'Stock Ember'])
    await block.read('selectedVariant').should.equal('veneer')
    await block.read('code').should.equal(VENEER)
    await block.read('variantNote').should.equal('Veneer is not released yet.')
    await block.read('variantToggleLabel').should.equal('Code variant')
    await a11yAudit()
  })

  test('a click selects a variant, saves it, and the copy button copies its code', async function () {
    await render(<template><CodeBlock @name="sample" @variants={{variants}} /></template>)
    const block = new CodeBlockHarness('sample')

    await block.selectVariant('stock')
    await block.read('selectedVariant').should.equal('stock')
    await block.read('code').should.equal(STOCK)
    await block.read('variantNote').should.equal(null)
    await the(localStorage.getItem(CODE_VARIANT_KEY)).should.equal('stock')

    await block.copy()
    await the(clipboard.text).should.equal(STOCK)

    // A click on the pressed item does not leave the block with no variant.
    await block.selectVariant('stock')
    await block.read('selectedVariant').should.equal('stock')
    await a11yAudit()
  })

  test('the saved choice selects the variant when the block renders', async function () {
    localStorage.setItem(CODE_VARIANT_KEY, 'stock')
    await render(<template><CodeBlock @name="sample" @variants={{variants}} /></template>)

    await new CodeBlockHarness('sample').read('selectedVariant').should.equal('stock')
  })

  test('a saved choice that the block does not have gives the first variant', async function () {
    localStorage.setItem(CODE_VARIANT_KEY, 'vue')
    await render(<template><CodeBlock @name="sample" @variants={{variants}} /></template>)

    await new CodeBlockHarness('sample').read('selectedVariant').should.equal('veneer')
  })

  test('all blocks on the page switch together', async function () {
    await render(
      <template>
        <CodeBlock @name="one" @variants={{variants}} />
        <CodeBlock @name="two" @variants={{same}} />
      </template>,
    )
    const one = new CodeBlockHarness('one')
    const two = new CodeBlockHarness('two')
    await two.read('variantNote').should.equal('No change on Veneer.')

    await one.selectVariant('stock')
    await two.read('selectedVariant').should.equal('stock')
    await two.read('variantNote').should.equal(null)
    await two.read('code').should.equal('<Foo />')
  })

  test('a choice in another tab switches the blocks of this one', async function () {
    await render(<template><CodeBlock @name="sample" @variants={{variants}} /></template>)
    const block = new CodeBlockHarness('sample')

    await chooseInAnotherTab('stock')
    await block.read('selectedVariant').should.equal('stock')
    await chooseInAnotherTab('veneer')
    await block.read('selectedVariant').should.equal('veneer')
  })

  test('Tab goes to the chosen variant, and the arrows move between the variants', async function () {
    await render(<template><CodeBlock @name="sample" @variants={{variants}} /></template>)
    const block = new CodeBlockHarness('sample')
    const toggle = block.variantToggle

    await tab()
    await toggle.read('focused').should.equal('veneer')
    await toggle.press('ArrowRight')
    await toggle.read('focused').should.equal('stock')
    // Each item is a native button: the browser turns Space and Enter into a click on it.
    await toggle.toggle(toggle.focused!)
    await block.read('selectedVariant').should.equal('stock')
    await block.read('code').should.equal(STOCK)
    await a11yAudit()
  })

  test('@variantsLabel names the toggle', async function () {
    await render(
      <template>
        <CodeBlock @name="sample" @variants={{variants}} @variantsLabel="Ember flavour" />
      </template>,
    )

    await new CodeBlockHarness('sample').read('variantToggleLabel').should.equal('Ember flavour')
  })
})
