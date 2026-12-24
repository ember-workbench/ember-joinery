import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { ComponentHarness, role, type Query } from '@harnessed-ts/core'
import { DocumentHarness, Harness, the } from '@ember-joinery/test-support'
import { FxDisclosure, FxToggle, FxToolbar } from 'test-app/tests/fixtures/harness/components'
import {
  FxDisclosureHarness,
  FxToggleHarness,
  FxToolbarHarness,
} from 'test-app/tests/fixtures/harness/harnesses'

/** A Joinery harness that also declares a Harnessed query. */
class BoldToolbar extends FxToolbarHarness {
  get bold(): Query {
    return this.elementBy(role('button', { name: 'Bold' }))
  }
}

const Toolbar = <template>
  <FxToolbar @name="format" @label="Format">
    <FxToggle @name="bold">Bold</FxToggle>
    <FxToggle @name="italic">Italic</FxToggle>
    <FxDisclosure @name="more" @label="More" />
  </FxToolbar>
</template>

module('Integration | test-support | Harness on Harnessed', function (hooks) {
  setupRenderingTest(hooks)

  test('every Joinery harness is a Harnessed ComponentHarness', async function (assert) {
    const toggle = new FxToggleHarness()
    assert.true(toggle instanceof ComponentHarness)
    assert.true(toggle instanceof Harness)
    assert.true(toggle instanceof FxToggleHarness)
  })

  test('read() gives a getter or a method as a promise, with should', async function (assert) {
    await render(Toolbar)
    const bold = new FxToggleHarness('bold')
    await bold.read('label').should.equal('Bold')
    await bold.read('isPressed').should.be.false()
    await bold.click()
    await bold.read('isPressed').should.be.true()
    await new FxToolbarHarness().read('values', 'item').should.eql([])
    assert.strictEqual(await bold.read('label'), 'Bold', 'it resolves to the value')
  })

  test('the harness asserts on its own instance with should', async function (assert) {
    class State {
      @tracked shown = true
    }
    const state = new State()
    await render(
      <template>
        {{#if state.shown}}
          <FxToggle @name="bold">Bold</FxToggle>
        {{/if}}
      </template>,
    )
    const bold = new FxToggleHarness('bold')
    await bold.should.not.be.absent()
    await bold.should.readAs('Bold')
    await new FxToggleHarness('italic').should.be.absent()
    await new FxToggleHarness({ index: 1 }).should.be.absent()

    state.shown = false
    await settled()
    await bold.should.be.absent()
    assert.true(await bold.isAbsent())
  })

  test('nth, first, last, all and each address each instance', async function (assert) {
    await render(Toolbar)
    const toggles = new FxToggleHarness()
    await toggles.nth(1).read('label').should.equal('Italic')
    await toggles.first().read('label').should.equal('Bold')
    await (await toggles.last()).read('label').should.equal('Italic')
    const labels: string[] = []
    await toggles.each(async toggle => void labels.push(toggle.label))
    assert.deepEqual(labels, ['Bold', 'Italic'])
    assert.strictEqual((await toggles.all()).length, 2)
  })

  test('Harnessed queries and child harnesses resolve inside the component', async function (assert) {
    await render(
      <template>
        <button type="button">Bold</button>
        {{Toolbar}}
      </template>,
    )
    const toolbar = new BoldToolbar()
    await toolbar.bold.click()
    await new FxToggleHarness('bold').read('isPressed').should.be.true()
    assert.strictEqual(await toolbar.bold.count(), 1, 'the button outside is not in scope')
  })

  test('the element readers read a part as a person sees it', async function (assert) {
    await render(Toolbar)
    const more = new FxDisclosureHarness()
    await more.textOf('trigger').should.equal('More')
    await more.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await more.tagNameOf('trigger').should.equal('button')
    await more.classesOf().should.eql([])
    await more.isFocusedAt('trigger').should.be.false()
    await more.toggle()
    await more.isFocusedAt('trigger').should.be.true()
    await more.locate('trigger').should.readAs('More')
    await more.styleOf('trigger', 'display').should.not.equal('none')
    await more.styleOf('content', 'content', '::before').should.equal('none')
    await new FxToolbarHarness().textOf().should.equal('Bold Italic More')
    await more.textOf(more.trigger).should.equal('More')
    const box = await more.boxOf('trigger')
    await the(box.width).should.be.above(0)
    assert.true(true)
  })

  test('the() gives any value a should', async function (assert) {
    await the([1, 2]).should.eql([1, 2])
    await the('Bold').should.not.equal('Italic')
    assert.strictEqual(await the(3), 3, 'it resolves to the value')
  })

  test('DocumentHarness reads the html and body elements', async function (assert) {
    const page = new DocumentHarness()
    document.body.classList.add('fx-marked')
    try {
      await page.classesOf('body').should.include('fx-marked')
      await page.tagNameOf().should.equal('html')
      await page.attributeOf('body', 'data-fx').should.be.null()
      assert.strictEqual(page.body, document.body)
    } finally {
      document.body.classList.remove('fx-marked')
    }
  })
})
