import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  Separator,
  separatorAria,
  type SeparatorOrientation,
} from '@ember-joinery/primitives/separator'
import { SeparatorHarness, the } from '@ember-joinery/test-support'

module('Integration | primitives | separator', function (hooks) {
  setupRenderingTest(hooks)

  test('it is an <hr> by default, a separator already', async function () {
    await render(
      <template>
        <p>Above</p>
        <Separator class="mine" />
        <p>Below</p>
      </template>,
    )
    const separator = new SeparatorHarness()
    await separator.tagNameOf('element').should.equal('hr')
    await separator.classesOf('element').should.include('mine')
    // an <hr>'s own role
    await separator.attributeOf('element', 'role').should.be.null()
    // horizontal is the role's default
    await separator.attributeOf('element', 'aria-orientation').should.be.null()
    await separator.attributeOf('element', 'aria-hidden').should.be.null()
    await separator.attributeOf('element', 'data-orientation').should.equal('horizontal')
    // no styles, so no slot
    await separator.attributeOf('element', 'data-slot').should.be.null()
    await separator.read('role').should.equal('separator')
    await separator.read('orientation').should.equal('horizontal')
    await separator.read('isDecorative').should.be.false()
    await a11yAudit()
  })

  test('with another tag it takes the separator role, and vertical is in its ARIA', async function () {
    await render(
      <template>
        <div style="display: flex">
          <span>Blog</span>
          <Separator @as="div" @name="vertical" @orientation="vertical" />
          <span>Docs</span>
        </div>
        <Separator @as="div" @name="horizontal" />
      </template>,
    )
    const vertical = new SeparatorHarness('vertical')
    await vertical.tagNameOf('element').should.equal('div')
    await vertical.attributeOf('element', 'role').should.equal('separator')
    await vertical.attributeOf('element', 'aria-orientation').should.equal('vertical')
    await vertical.attributeOf('element', 'data-orientation').should.equal('vertical')
    await vertical.read('orientation').should.equal('vertical')
    await vertical.read('role').should.equal('separator')

    const horizontal = new SeparatorHarness('horizontal')
    await horizontal.attributeOf('element', 'role').should.equal('separator')
    await horizontal.attributeOf('element', 'aria-orientation').should.be.null()
    await horizontal.read('orientation').should.equal('horizontal')
    await a11yAudit()
  })

  test('a decorative separator is hidden from assistive technology, and shows its block', async function () {
    await render(
      <template>
        <nav aria-label="Breadcrumb">
          <ol>
            <li><a href="#home">Home</a></li>
            <Separator @as="li" @decorative={{true}} @name="slash">/</Separator>
            <li>Docs</li>
          </ol>
        </nav>
        <Separator @decorative={{true}} @name="rule">ignored</Separator>
        <Separator @as="span" @name="semantic">ignored</Separator>
      </template>,
    )
    const slash = new SeparatorHarness('slash')
    await slash.tagNameOf('element').should.equal('li')
    await slash.textOf('element').should.equal('/')
    await slash.attributeOf('element', 'role').should.equal('none')
    await slash.attributeOf('element', 'aria-hidden').should.equal('true')
    await slash.attributeOf('element', 'aria-orientation').should.be.null()
    await slash.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await slash.read('isDecorative').should.be.true()
    await slash.read('role').should.equal('none')

    const rule = new SeparatorHarness('rule')
    await rule.tagNameOf('element').should.equal('hr')
    // an <hr> is void: nothing inside
    await rule.textOf('element').should.equal('')
    await rule.read('isDecorative').should.be.true()
    // a semantic separator's content isn't read, so it isn't shown
    await new SeparatorHarness('semantic').textOf('element').should.equal('')
    await a11yAudit()
  })

  test('it follows its arguments', async function () {
    class State {
      @tracked orientation: SeparatorOrientation = 'horizontal'
      @tracked decorative = false
    }
    const state = new State()
    await render(
      <template>
        <Separator @as="div" @orientation={{state.orientation}} @decorative={{state.decorative}} />
      </template>,
    )
    const separator = new SeparatorHarness()
    state.orientation = 'vertical'
    await settled()
    await separator.read('orientation').should.equal('vertical')
    await separator.attributeOf('element', 'aria-orientation').should.equal('vertical')
    state.decorative = true
    await settled()
    await separator.read('isDecorative').should.be.true()
    await separator.attributeOf('element', 'aria-orientation').should.be.null()
    // from data-orientation
    await separator.read('orientation').should.equal('vertical')
    await a11yAudit()
  })

  test("separatorAria() is what it renders, for an element of one's own", async function () {
    await the(separatorAria()).should.eql({
      role: 'separator',
      'aria-orientation': undefined,
      'aria-hidden': undefined,
      'data-orientation': 'horizontal',
    })
    await the(separatorAria({ tag: 'HR', orientation: 'vertical' })).should.eql({
      role: undefined,
      'aria-orientation': 'vertical',
      'aria-hidden': undefined,
      'data-orientation': 'vertical',
    })
    await the(separatorAria({ decorative: true, orientation: 'vertical' })).should.eql({
      role: 'none',
      'aria-orientation': undefined,
      'aria-hidden': 'true',
      'data-orientation': 'vertical',
    })
    await a11yAudit()
  })

  test('the harness says which separator it is pointed at', async function (assert) {
    await render(<template><Separator @name="one" /></template>)
    assert.throws(() => new SeparatorHarness('two').element, /no separator "two" found/)
    await a11yAudit()
  })
})
