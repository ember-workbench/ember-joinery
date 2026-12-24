import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { array, fn, hash } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Resizable,
  ResizableHandle,
  ResizablePanel,
  adjustLayout,
  validateLayout,
  type PanelConstraints,
  type ResizableLayoutMap,
  type ResizableLayoutMeta,
} from '@ember-joinery/primitives/resizable'
import { ResizableHarness, pressKey, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The group's size in the tests: 400 by 200 pixels, with 0-width handles. */
const GROUP = 'width: 400px; height: 200px'

function constraints(...partial: Partial<PanelConstraints>[]): PanelConstraints[] {
  return partial.map(p => ({
    minSize: 0,
    maxSize: 100,
    collapsible: false,
    collapsedSize: 0,
    disabled: false,
    ...p,
  }))
}

module('Integration | primitives | resizable', function (hooks) {
  setupRenderingTest(hooks)

  test('panels share the group, and each handle is a window splitter for the panel before it', async function () {
    await render(
      <template>
        <Resizable @name="layout" style={{GROUP}} as |r|>
          <r.Panel @id="sidebar" @defaultSize="25%">Sidebar</r.Panel>
          <r.Handle aria-label="Resize the sidebar" />
          <r.Panel @id="content">Content</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness('layout')

    await layout.read('orientation').should.equal('horizontal')
    await layout.attributeOf('element', 'data-slot').should.equal('resizable')
    await layout.styleOf('element', 'display').should.equal('flex')
    await layout.styleOf('element', 'flex-direction').should.equal('row')
    // the panel without a size takes the rest
    await layout.read('sizes').should.eql([25, 75])

    const handle = layout.handle(0)
    await layout.attributeOf(handle, 'role').should.equal('separator')
    await layout.attributeOf(handle, 'tabindex').should.equal('0')
    // a splitter between side-by-side panes
    await layout.attributeOf(handle, 'aria-orientation').should.equal('vertical')
    await layout.attributeOf(handle, 'aria-valuenow').should.equal('25')
    await layout.attributeOf(handle, 'aria-valuemin').should.equal('0')
    await layout.attributeOf(handle, 'aria-valuemax').should.equal('100')
    await layout.attributeOf(handle, 'data-separator').should.equal('inactive')
    // aria-controls
    await layout.read('controls', 0).should.equal(layout.panel('sidebar'))
    await layout.attributeOf(layout.panel('sidebar'), 'id').should.equal('sidebar')
    await layout.attributeOf(layout.panel('sidebar'), 'data-panel').should.not.be.null()
    await a11yAudit()
  })

  test('without sizes the panels share equally, and stacked panels resize with Up and Down', async function () {
    await render(
      <template>
        <Resizable @orientation="vertical" style={{GROUP}} as |r|>
          <r.Panel>One</r.Panel>
          <r.Handle aria-label="Resize one" />
          <r.Panel>Two</r.Panel>
          <r.Handle aria-label="Resize two" />
          <r.Panel>Three</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('orientation').should.equal('vertical')
    await layout.styleOf('element', 'flex-direction').should.equal('column')
    await layout.attributeOf(layout.handle(0), 'aria-orientation').should.equal('horizontal')
    await layout.read('sizes').should.eql([33.3, 33.3, 33.3])

    // the key is used
    await the(await layout.press(0, 'ArrowDown')).should.be.true()
    await layout.read('sizes').should.eql([38.3, 28.3, 33.3])
    // aria-valuenow follows
    await the(Math.round(layout.valueNow(0))).should.equal(38)
    await layout.press(0, 'ArrowUp')
    await layout.press(0, 'ArrowUp')
    await layout.read('sizes').should.eql([28.3, 38.3, 33.3])
    await layout.press(0, 'ArrowLeft')
    // Left and Right do nothing here
    await layout.read('sizes').should.eql([28.3, 38.3, 33.3])
    await a11yAudit()
  })

  test('the keyboard: arrows move by 5%, Shift by 10%, Home and End to the limits', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @defaultSize="50%" @minSize="20%" @maxSize="70%">A</r.Panel>
          <r.Handle aria-label="Resize A" />
          <r.Panel>B</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('range', 0).should.eql({ min: 20, max: 70 })

    await layout.press(0, 'ArrowRight')
    await layout.read('sizes').should.eql([55, 45])
    await layout.press(0, 'ArrowLeft', { shiftKey: true })
    await layout.read('sizes').should.eql([45, 55])
    await layout.press(0, 'End')
    // End: the most the panel can take
    await layout.read('sizes').should.eql([70, 30])
    await layout.press(0, 'ArrowRight')
    // no further than its maximum
    await layout.read('sizes').should.eql([70, 30])
    await layout.press(0, 'Home')
    // Home: its minimum
    await layout.read('sizes').should.eql([20, 80])
    await layout.read('handleState', 0).should.equal('focus')
    await a11yAudit()
  })

  test('a drag resizes the panels either side, within their limits', async function () {
    const changes: number[][] = []
    const changed: [number[], ResizableLayoutMap, ResizableLayoutMeta][] = []
    const onChange = (sizes: number[]) => changes.push(sizes)
    const onChanged = (sizes: number[], map: ResizableLayoutMap, meta: ResizableLayoutMeta) =>
      changed.push([sizes, map, meta])
    await render(
      <template>
        <Resizable
          style={{GROUP}}
          @onLayoutChange={{onChange}}
          @onLayoutChanged={{onChanged}}
          as |r|
        >
          <r.Panel @id="left" @minSize="25%">Left</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel @id="right" @minSize="100px">Right</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    // the first layout is told
    await the(changes).should.eql([[50, 50]])
    await the(changed).should.eql([
      [[50, 50], { left: 50, right: 50 }, { isUserInteraction: false }],
    ])

    await layout.drag(0, 40)
    // 40px of 400 is 10%
    await layout.read('sizes').should.eql([60, 40])
    // told on every move
    await the(changes).should.have.length(5)
    // and once when it is over
    await the(changed).should.have.length(2)
    await the(changed[1]).should.eql([
      [60, 40],
      { left: 60, right: 40 },
      { isUserInteraction: true },
    ])

    await layout.drag(0, 200)
    // the right panel keeps its 100px
    await layout.read('sizes').should.eql([75, 25])
    await layout.drag(0, -400)
    // the left keeps its 25%
    await layout.read('sizes').should.eql([25, 75])
    await a11yAudit()
  })

  test('the handle shows its state: hover, dragging, focus', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel>A</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.hover(0)
    await layout.read('handleState', 0).should.equal('hover')
    await layout.styleOf(layout.handle(0), 'cursor').should.equal('col-resize')
    await layout.hover(0, false)
    await layout.read('handleState', 0).should.equal('inactive')
    await layout.focus(0)
    await layout.read('handleState', 0).should.equal('focus')
    await a11yAudit()
  })

  test('a collapsible panel snaps closed past its threshold, and Enter toggles it', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @id="nav" @defaultSize="30%" @minSize="20%" @collapsible={{true}} as |panel|>
            <span data-test-collapsed>{{if panel.isCollapsed "collapsed" "open"}}</span>
          </r.Panel>
          <r.Handle aria-label="Resize the navigation" />
          <r.Panel>Content</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('isCollapsed', 'nav').should.be.false()
    // it can collapse to 0
    await layout.read('range', 0).should.eql({ min: 0, max: 100 })

    await layout.drag(0, -60)
    // held at its minimum, short of the threshold (10%)
    await layout.read('sizes').should.eql([20, 80])
    await layout.drag(0, -24)
    // still short: 6% past its minimum
    await layout.read('sizes').should.eql([20, 80])
    await layout.drag(0, -44)
    // past it: collapsed
    await layout.read('sizes').should.eql([0, 100])
    await layout.read('isCollapsed', 'nav').should.be.true()
    // the panel yields its state
    await new FixtureHarness('collapsed').textOf().should.equal('collapsed')

    await layout.press(0, 'Enter')
    // Enter expands it to the size it had
    await layout.read('sizes').should.eql([20, 80])
    await layout.press(0, 'Enter')
    // and collapses it again
    await layout.read('sizes').should.eql([0, 100])
    await layout.press(0, 'ArrowRight')
    // an arrow opens it to its minimum in one step
    await layout.read('sizes').should.eql([20, 80])
    await layout.press(0, 'ArrowLeft')
    // and closes it in one step from there
    await layout.read('sizes').should.eql([0, 100])
    await a11yAudit()
  })

  test('right to left, the first panel is on the right, and Left and a drag left grow it', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Resizable style={{GROUP}} as |r|>
            <r.Panel @id="first">First</r.Panel>
            <r.Handle aria-label="Resize" />
            <r.Panel @id="second">Second</r.Panel>
          </Resizable>
        </DirectionProvider>
      </template>,
    )
    const layout = new ResizableHarness()
    const first = await layout.boxOf(layout.panel('first'))
    const second = await layout.boxOf(layout.panel('second'))
    // the first panel is on the right
    await the(first.left).should.be.above(second.left)

    await layout.press(0, 'ArrowLeft')
    // Left moves the handle left: the first panel grows
    await layout.read('sizes').should.eql([55, 45])
    await layout.press(0, 'ArrowRight')
    await layout.press(0, 'ArrowRight')
    await layout.read('sizes').should.eql([45, 55])
    await layout.drag(0, -40)
    // a drag left grows it too
    await layout.read('sizes').should.eql([55, 45])
    await a11yAudit()
  })

  test('@dir overrides the document direction', async function () {
    await render(
      <template>
        <Resizable @dir="rtl" style={{GROUP}} as |r|>
          <r.Panel>A</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.press(0, 'ArrowLeft')
    await layout.read('sizes').should.eql([55, 45])
    await a11yAudit()
  })

  test('sizes take units: pixels, rem and percent', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @defaultSize={{100}}>100px</r.Panel>
          <r.Handle aria-label="Resize one" />
          <r.Panel @defaultSize="5rem">5rem</r.Panel>
          <r.Handle aria-label="Resize two" />
          <r.Panel @minSize="60">At least 60%</r.Panel>
        </Resizable>
        <Resizable @name="all" style={{GROUP}} as |r|>
          <r.Panel @defaultSize="30">30</r.Panel>
          <r.Handle aria-label="Resize three" />
          <r.Panel @defaultSize="45%">45%</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    // 100px gives way to the last panel's 60%
    await layout.read('sizes').should.eql([20, 20, 60])
    // sizes that leave space over grow to fill it, in proportion
    await new ResizableHarness('all').read('sizes').should.eql([40, 60])
    await a11yAudit()
  })

  test('@defaultLayout, by order or by id, and setLayout()', async function () {
    await render(
      <template>
        <Resizable @defaultLayout={{array 20 80}} style={{GROUP}} as |r|>
          <r.Panel>A</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
          <button type="button" data-test-set {{on "click" (fn r.setLayout (array 60 40))}}>
            Set
          </button>
          <output data-test-layout>{{join r.layout}}</output>
        </Resizable>
        <Resizable @name="by-id" @defaultLayout={{hash b=70 a=30}} style={{GROUP}} as |r|>
          <r.Panel @id="a">A</r.Panel>
          <r.Handle aria-label="Resize by id" />
          <r.Panel @id="b">B</r.Panel>
        </Resizable>
      </template>,
    )
    await new ResizableHarness().read('sizes').should.eql([20, 80])
    await new ResizableHarness('by-id').read('sizes').should.eql([30, 70])
    // the layout is yielded, and tracked
    await new FixtureHarness('layout').textOf().should.equal('20,80')
    await new FixtureHarness('set').locate().click()
    await new ResizableHarness().read('sizes').should.eql([60, 40])
    await new FixtureHarness('layout').textOf().should.equal('60,40')
    await a11yAudit()
  })

  test("a panel's API resizes, collapses and expands it", async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @collapsible={{true}} @minSize="10%" as |panel|>
            <button type="button" data-test-resize {{on "click" (fn panel.resize "40%")}}>
              40%
            </button>
            <button type="button" data-test-collapse {{on "click" panel.collapse}}>Collapse</button>
            <button type="button" data-test-expand {{on "click" panel.expand}}>Expand</button>
            <output data-test-size>{{panel.size}}</output>
          </r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    const press = (id: string) => new FixtureHarness(id).locate().click()
    const size = new FixtureHarness('size')
    await size.textOf().should.equal('50')
    await press('resize')
    await layout.read('sizes').should.eql([40, 60])
    // the size is tracked
    await size.textOf().should.equal('40')
    await press('collapse')
    await layout.read('sizes').should.eql([0, 100])
    await layout.read('isCollapsed', 0).should.be.true()
    await press('expand')
    // back to the size it had
    await layout.read('sizes').should.eql([40, 60])
    await a11yAudit()
  })

  test('a double-click puts a panel back to its default size', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @defaultSize="30%">A</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
          <r.Handle aria-label="Resize again" @disableDoubleClick={{true}} />
          <r.Panel @defaultSize="20%">C</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('sizes').should.eql([30, 50, 20])
    await layout.press(0, 'ArrowRight')
    await layout.press(1, 'ArrowLeft')
    await layout.read('sizes').should.eql([35, 40, 25])
    await layout.doubleClick(0)
    await layout.read('sizes').should.eql([30, 45, 25])
    await layout.doubleClick(1)
    // @disableDoubleClick
    await layout.read('sizes').should.eql([30, 45, 25])
    await a11yAudit()
  })

  test('F6 moves focus to the next handle, and Shift+F6 back', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel>A</r.Panel>
          <r.Handle aria-label="One" />
          <r.Panel>B</r.Panel>
          <r.Handle aria-label="Two" />
          <r.Panel>C</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.focus(0)
    await pressKey('F6')
    await layout.isFocusedAt(layout.handle(1)).should.be.true()
    await pressKey('F6')
    // it wraps
    await layout.isFocusedAt(layout.handle(0)).should.be.true()
    await pressKey('F6', { shiftKey: true })
    await layout.isFocusedAt(layout.handle(1)).should.be.true()
    await a11yAudit()
  })

  test('a disabled group or handle leaves the tab order and ignores keys and drags', async function () {
    class State {
      @tracked disabled = true
    }
    const state = new State()
    await render(
      <template>
        <Resizable @disabled={{state.disabled}} style={{GROUP}} as |r|>
          <r.Panel>A</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
          <r.Handle aria-label="Resize again" @disabled={{true}} />
          <r.Panel @disabled={{true}}>C</r.Panel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('isHandleDisabled', 0).should.be.true()
    await layout.attributeOf(layout.handle(0), 'tabindex').should.be.null()
    await layout.attributeOf(layout.handle(0), 'data-separator').should.equal('disabled')
    await layout.drag(0, 40)
    await layout.read('sizes').should.eql([33.3, 33.3, 33.3])

    state.disabled = false
    await rerender()
    await settled()
    await layout.read('isHandleDisabled', 0).should.be.false()
    await layout.attributeOf(layout.handle(0), 'tabindex').should.equal('0')
    // a handle of its own
    await layout.read('isHandleDisabled', 1).should.be.true()
    await layout.press(0, 'ArrowRight')
    await layout.read('sizes').should.eql([38.3, 28.3, 33.3])
    await layout.attributeOf(layout.panel(2), 'data-disabled').should.not.be.null()
    await layout.press(0, 'End')
    // the disabled panel keeps its size
    await layout.read('sizes').should.eql([66.7, 0, 33.3])
    await a11yAudit()
  })

  test('a panel that comes later takes its size, and the others make room; one that goes gives its space back', async function () {
    class State {
      @tracked showRight = false
    }
    const state = new State()
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @id="left" @defaultSize="30%">Left</r.Panel>
          <r.Handle aria-label="Resize left" />
          <r.Panel @id="main">Main</r.Panel>
          {{#if state.showRight}}
            <r.Handle aria-label="Resize right" />
            <r.Panel @id="right" @defaultSize="20%">Right</r.Panel>
          {{/if}}
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('sizes').should.eql([30, 70])
    state.showRight = true
    await settled()
    await layout.read('panels').should.have.length(3)
    // scaled to fit the new one in
    await layout.read('sizes').should.eql([25, 58.3, 16.7])
    state.showRight = false
    await settled()
    await layout.read('sizes').should.eql([30, 70])
    await a11yAudit()
  })

  test('a panel can hold a group of its own, and each group has its own panels', async function () {
    await render(
      <template>
        <Resizable @name="outer" style={{GROUP}} as |outer|>
          <outer.Panel>One</outer.Panel>
          <outer.Handle aria-label="Resize one" />
          <outer.Panel>
            <Resizable @name="inner" @orientation="vertical" style="height: 100%" as |inner|>
              <inner.Panel @defaultSize="25%">Two</inner.Panel>
              <inner.Handle aria-label="Resize two" />
              <inner.Panel>Three</inner.Panel>
            </Resizable>
          </outer.Panel>
        </Resizable>
      </template>,
    )
    const outer = new ResizableHarness('outer')
    const inner = new ResizableHarness('inner')
    await outer.read('panels').should.have.length(2)
    await outer.read('handles').should.have.length(1)
    await inner.read('panels').should.have.length(2)
    await inner.read('sizes').should.eql([25, 75])
    await inner.press(0, 'ArrowDown')
    await inner.read('sizes').should.eql([30, 70])
    // the outer group is left alone
    await outer.read('sizes').should.eql([50, 50])
    await a11yAudit()
  })

  test('@onResize tells each panel its size, in percent and pixels', async function () {
    const sizes: [number, number, string][] = []
    const onResize = (size: { asPercentage: number; inPixels: number }, id: string) =>
      sizes.push([size.asPercentage, size.inPixels, id])
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <r.Panel @id="a" @onResize={{onResize}}>A</r.Panel>
          <r.Handle aria-label="Resize" />
          <r.Panel>B</r.Panel>
        </Resizable>
      </template>,
    )
    await the(sizes).should.eql([[50, 200, 'a']])
    await new ResizableHarness().press(0, 'ArrowRight')
    await the(sizes[1]).should.eql([55, 220, 'a'])
    await a11yAudit()
  })

  test('the parts come as modifiers for elements of your own, and as components on their own', async function () {
    await render(
      <template>
        <Resizable style={{GROUP}} as |r|>
          <section {{r.panel defaultSize="40%" id="own"}} aria-label="Own panel">Own</section>
          <div {{r.handle}} aria-label="Resize"></div>
          <ResizablePanel @id="imported">Imported</ResizablePanel>
          <ResizableHandle aria-label="Resize again" />
          <ResizablePanel>Last</ResizablePanel>
        </Resizable>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.read('panels').should.have.length(3)
    await layout.tagNameOf(layout.panel('own')).should.equal('section')
    await layout.attributeOf(layout.handle(0), 'role').should.equal('separator')
    await layout.attributeOf(layout.handle(0), 'tabindex').should.equal('0')
    await layout.read('sizes').should.eql([40, 30, 30])
    await layout.press(1, 'ArrowRight')
    await layout.read('sizes').should.eql([40, 35, 25])
    await a11yAudit()
  })

  test('adjustLayout and validateLayout, the layout math', async function () {
    const c = constraints({ minSize: 10 }, {}, { minSize: 20 })
    await the(
      adjustLayout({
        delta: 30,
        initial: [30, 30, 40],
        previous: [30, 30, 40],
        constraints: c,
        pivot: [0, 1],
        trigger: 'pointer',
      }),
    ).should.eql([60, 0, 40])
    // the shrinking side gives up space beyond the nearest panel, down to its minimum
    await the(
      adjustLayout({
        delta: 50,
        initial: [30, 30, 40],
        previous: [30, 30, 40],
        constraints: c,
        pivot: [0, 1],
        trigger: 'pointer',
      }),
    ).should.eql([80, 0, 20])
    // scaled to 100
    await the(validateLayout([1, 1, 2], c)).should.eql([25, 25, 50])
    // minimums hold
    await the(validateLayout([5, 75, 20], c)).should.eql([10, 70, 20])
  })
})

/** `{{join list}}`: the items with commas. */
function join(list: readonly number[]): string {
  return list.join(',')
}
