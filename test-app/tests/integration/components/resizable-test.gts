import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ResizableHandle, ResizablePanel, ResizablePanelGroup } from '@ember-joinery/ember'
import { the } from '@ember-joinery/test-support'
import { ResizableHarness } from 'test-app/tests/helpers/harnesses/components/resizable'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const GROUP = 'width: 400px; height: 200px'

module('Integration | components | resizable', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's slots and classes on Joinery's resizable group", async function () {
    await render(
      <template>
        <ResizablePanelGroup @name="layout" @orientation="horizontal" style={{GROUP}}>
          <ResizablePanel @defaultSize="50%">One</ResizablePanel>
          <ResizableHandle @withHandle={{true}} aria-label="Resize one" />
          <ResizablePanel @defaultSize="50%">Two</ResizablePanel>
        </ResizablePanelGroup>
      </template>,
    )
    const layout = new ResizableHarness('layout')
    await layout.classesOf().should.include('jn-resizable-panel-group')
    await layout.attributeOf('element', 'data-slot').should.equal('resizable-panel-group')
    await layout.attributeOf('element', 'data-orientation').should.equal('horizontal')
    for (const panel of layout.panels)
      await layout.attributeOf(panel, 'data-slot').should.equal('resizable-panel')
    const handle = layout.handle(0)
    await layout.classesOf(handle).should.include('jn-resizable-handle')
    await layout.attributeOf(handle, 'data-slot').should.equal('resizable-handle')
    await layout.attributeOf(handle, 'role').should.equal('separator')
    await layout.attributeOf(handle, 'aria-orientation').should.equal('vertical')
    // @withHandle draws the grip
    await layout.locate(layout.grip(0)).should.not.be.absent()
    await layout.read('sizes').should.eql([50, 50])
    await a11yAudit()
  })

  test('its style sheet draws the handle: a 1px line, and a grip across it', async function () {
    await render(
      <template>
        <ResizablePanelGroup @name="across" style={{GROUP}}>
          <ResizablePanel>One</ResizablePanel>
          <ResizableHandle @withHandle={{true}} aria-label="Resize" />
          <ResizablePanel>Two</ResizablePanel>
        </ResizablePanelGroup>
        <ResizablePanelGroup @name="stacked" @orientation="vertical" style={{GROUP}}>
          <ResizablePanel>One</ResizablePanel>
          <ResizableHandle @withHandle={{true}} aria-label="Resize stacked" />
          <ResizablePanel>Two</ResizablePanel>
        </ResizablePanelGroup>
        <ResizablePanelGroup @name="plain" style={{GROUP}}>
          <ResizablePanel>One</ResizablePanel>
          <ResizableHandle aria-label="Resize plain" />
          <ResizablePanel>Two</ResizablePanel>
        </ResizablePanelGroup>
      </template>,
    )
    const across = new ResizableHarness('across')
    const handle = across.handle(0)
    // w-px
    await across.styleOf(handle, 'width').should.equal('1px')
    // the height of the group
    await across.styleOf(handle, 'height').should.equal('200px')
    await across.styleOf(handle, 'display').should.equal('flex')
    await across.styleOf(handle, 'position').should.equal('relative')
    const line = await across.styleOf(handle, 'background-color')
    // bg-border
    await the(line).should.not.equal('rgba(0, 0, 0, 0)')
    const grip = across.grip(0)
    // h-6
    await across.styleOf(grip, 'height').should.equal('24px')
    // w-1
    await across.styleOf(grip, 'width').should.equal('4px')
    await across.styleOf(grip, 'z-index').should.equal('10')
    // bg-border
    await across.styleOf(grip, 'background-color').should.equal(line)
    // a wider hit area: after:w-1
    await across.styleOf(handle, 'width', '::after').should.equal('4px')
    await across.styleOf(handle, 'position', '::after').should.equal('absolute')

    const stacked = new ResizableHarness('stacked')
    // stacked, the line runs across: h-px
    await stacked.styleOf(stacked.handle(0), 'height').should.equal('1px')
    // w-full
    await stacked.styleOf(stacked.handle(0), 'width').should.equal('400px')
    // and the grip turns: rotate-90
    await stacked.styleOf(stacked.grip(0), 'rotate').should.not.equal('none')
    // after:h-1
    await stacked.styleOf(stacked.handle(0), 'height', '::after').should.equal('4px')

    const plain = new ResizableHarness('plain')
    await plain.locate(plain.grip(0)).should.be.absent()
    await a11yAudit()
  })

  test('it resizes from the keyboard and the pointer, and a focused handle shows a ring', async function () {
    await render(
      <template>
        <ResizablePanelGroup style={{GROUP}}>
          <ResizablePanel @defaultSize="25%" @minSize="10%">Sidebar</ResizablePanel>
          <ResizableHandle @withHandle={{true}} aria-label="Resize the sidebar" />
          <ResizablePanel @defaultSize="75%">Content</ResizablePanel>
        </ResizablePanelGroup>
      </template>,
    )
    const layout = new ResizableHarness()
    await layout.press(0, 'ArrowRight')
    await layout.read('sizes').should.eql([30, 70])
    await layout.press(0, 'Home')
    await layout.read('sizes').should.eql([10, 90])
    await layout.drag(0, 80)
    // 80px of the 399 the panels share
    await the(layout.sizes.map(Math.round)).should.eql([30, 70])
    await layout.focus(0)
    await layout.read('handleHasFocus', 0).should.be.true()
    await a11yAudit()
  })

  test('right to left, the first panel is on the right and the arrows follow', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ResizablePanelGroup style={{GROUP}}>
            <ResizablePanel @defaultSize="50%">واحد</ResizablePanel>
            <ResizableHandle @withHandle={{true}} aria-label="تغيير الحجم" />
            <ResizablePanel @defaultSize="50%">اثنان</ResizablePanel>
          </ResizablePanelGroup>
        </DirectionProvider>
      </template>,
    )
    const layout = new ResizableHarness()
    const [first, second] = layout.panels
    // the first panel is on the right
    await the(first!.offsetLeft).should.be.above(second!.offsetLeft)
    await layout.press(0, 'ArrowLeft')
    await layout.read('sizes').should.eql([55, 45])
    await a11yAudit()
  })

  test('the group yields its parts and its layout', async function () {
    await render(
      <template>
        <ResizablePanelGroup style={{GROUP}} as |g|>
          <g.Panel @id="a">A</g.Panel>
          <g.Handle aria-label="Resize" />
          <g.Panel @id="b">B</g.Panel>
          <output data-test-count>{{g.layout.length}}</output>
        </ResizablePanelGroup>
      </template>,
    )
    await new ResizableHarness().read('sizes').should.eql([50, 50])
    await new FixtureHarness('count').textOf().should.equal('2')
    await a11yAudit()
  })
})
