import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Separator,
  asSeparator,
  separatorAttributes,
  separatorClasses,
  type SeparatorOrientation,
} from '@ember-joinery/ember'
import { SeparatorHarness, the } from '@ember-joinery/test-support'

/** What a CSS colour (`var(--border)`) computes to here, to compare with a rendered one. */
function color(value: string): string {
  const probe = document.createElement('div')
  probe.style.backgroundColor = value
  getRootElement().append(probe)
  const computed = getComputedStyle(probe).backgroundColor
  probe.remove()
  return computed
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | components | separator', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a decorative div with upstream classes and data attributes', async function () {
    await render(<template><Separator /></template>)
    const separator = new SeparatorHarness()
    await separator.tagNameOf('element').should.equal('div')
    await separator.classesOf('element').should.include('jn-separator')
    await separator.attributeOf('element', 'data-slot').should.equal('separator')
    await separator.attributeOf('element', 'data-orientation').should.equal('horizontal')
    // Radix's decorative separator
    await separator.attributeOf('element', 'role').should.equal('none')
    await separator.attributeOf('element', 'aria-hidden').should.equal('true')
    await separator.attributeOf('element', 'data-test-jn').should.equal('separator')
    // decorative by default, as upstream
    await separator.read('isDecorative').should.be.true()
    await separator.read('orientation').should.equal('horizontal')
    await a11yAudit()
  })

  test('its style sheet draws a 1px line across, or down its row', async function () {
    await render(
      <template>
        <div style="width: 300px">
          <Separator @name="horizontal" />
        </div>
        <div style="display: flex; height: 20px; align-items: center; gap: 16px">
          <div>Blog</div>
          <Separator @name="vertical" @orientation="vertical" />
          <div>Docs</div>
        </div>
      </template>,
    )
    const horizontal = new SeparatorHarness('horizontal')
    // data-horizontal:h-px
    await horizontal.styleOf('element', 'height').should.equal('1px')
    // data-horizontal:w-full
    await horizontal.styleOf('element', 'width').should.equal('300px')
    // bg-border
    await horizontal.styleOf('element', 'background-color').should.equal(color('var(--border)'))
    await horizontal.styleOf('element', 'flex-shrink').should.equal('0')

    const vertical = new SeparatorHarness('vertical')
    await vertical.read('orientation').should.equal('vertical')
    // data-vertical:w-px
    await vertical.styleOf('element', 'width').should.equal('1px')
    // data-vertical:self-stretch: the height of its row
    await vertical.styleOf('element', 'height').should.equal('20px')
    await a11yAudit()
  })

  test('@decorative={{false}} makes it a separator assistive technology reads', async function () {
    await render(
      <template>
        <Separator @name="semantic" @decorative={{false}} />
        <div style="display: flex; height: 20px">
          <Separator @name="vertical" @decorative={{false}} @orientation="vertical" />
        </div>
      </template>,
    )
    const semantic = new SeparatorHarness('semantic')
    await semantic.attributeOf('element', 'role').should.equal('separator')
    await semantic.attributeOf('element', 'aria-hidden').should.be.null()
    await semantic.attributeOf('element', 'aria-orientation').should.be.null()
    await semantic.read('isDecorative').should.be.false()
    await semantic.read('role').should.equal('separator')
    const vertical = new SeparatorHarness('vertical')
    await vertical.attributeOf('element', 'aria-orientation').should.equal('vertical')
    await vertical.read('orientation').should.equal('vertical')
    await a11yAudit()
  })

  test('it takes attributes, @as and a class of its own', async function () {
    await render(
      <template>
        <ul style="width: 200px">
          <li>One</li>
          <Separator @as="li" @name="item" class="mine" />
          <li>Two</li>
        </ul>
        <Separator @as="hr" @name="hr" @decorative={{false}} />
      </template>,
    )
    const item = new SeparatorHarness('item')
    await item.tagNameOf('element').should.equal('li')
    await item.classesOf('element').should.include('mine')
    await item.classesOf('element').should.include('jn-separator')
    await item.styleOf('element', 'height').should.equal('1px')
    const hr = new SeparatorHarness('hr')
    await hr.tagNameOf('element').should.equal('hr')
    // an <hr>'s own
    await hr.attributeOf('element', 'role').should.be.null()
    await hr.read('role').should.equal('separator')
    // no border of its own
    await hr.styleOf('element', 'height').should.equal('1px')
    await hr.styleOf('element', 'border-top-width').should.equal('0px')
    await a11yAudit()
  })

  test('keyboard: a separator takes no focus (it is not the splitter of Resizable)', async function () {
    await render(<template><Separator @decorative={{false}} /></template>)
    const separator = new SeparatorHarness()
    await the(separator.element.tabIndex).should.equal(-1)
    separator.element.focus()
    await separator.isFocusedAt('element').should.be.false()
    await a11yAudit()
  })

  test('the asSeparator modifier makes any element a separator, and follows its arguments', async function () {
    class State {
      @tracked orientation: SeparatorOrientation = 'horizontal'
    }
    const state = new State()
    await render(
      <template>
        <Separator @name="x" data-case="component" />
        <div data-case="modifier" {{asSeparator name="x"}}></div>
        <Separator @name="y" @decorative={{false}} @orientation="vertical" data-case="component" />
        <div
          data-case="modifier"
          {{asSeparator name="y" decorative=false orientation="vertical"}}
        ></div>
        <div style="display: flex; height: 20px">
          <span {{asSeparator name="live" orientation=state.orientation}}></span>
        </div>
      </template>,
    )
    const components = FixtureHarness.byCase('component').elements
    const modifiers = FixtureHarness.byCase('modifier').elements
    for (const [index, component] of components.entries()) {
      // the same
      await the(rendering(component)).should.eql(rendering(modifiers[index]!))
    }
    const first = components[0]!
    await the(rendering(first).classes).should.eql(separatorClasses().split(' ').sort())
    for (const [name, value] of Object.entries(separatorAttributes({ name: 'x' }))) {
      // the attribute `name`
      await FixtureHarness.byCase('component')
        .attributeOf('element', name)
        .should.equal(value ?? null)
    }

    const live = new SeparatorHarness('live')
    await live.styleOf('element', 'height').should.equal('1px')
    state.orientation = 'vertical'
    await settled()
    // it follows
    await live.read('orientation').should.equal('vertical')
    await live.styleOf('element', 'width').should.equal('1px')
    await live.styleOf('element', 'height').should.equal('20px')
    await a11yAudit()
  })

  test('RTL: a vertical separator stays between its neighbours, which swap sides', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="display: flex; height: 20px; gap: 16px">
            <div data-test-first>مدونة</div>
            <Separator @name="rtl" @orientation="vertical" />
            <div data-test-second>المستندات</div>
          </div>
          <div style="width: 300px"><Separator @name="across" /></div>
        </DirectionProvider>
      </template>,
    )
    const separator = await new SeparatorHarness('rtl').boxOf()
    const first = await fixture('first').boxOf()
    const second = await fixture('second').boxOf()
    // the first item is on the right
    await the(first.left).should.be.above(separator.right)
    // the second on the left
    await the(second.right).should.be.below(separator.left)
    await new SeparatorHarness('across').styleOf('element', 'width').should.equal('300px')
    await a11yAudit()
  })
})
