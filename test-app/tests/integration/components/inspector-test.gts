import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, settled, triggerEvent } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Inspector, inspectorStateFromCookie, type InspectorLayout } from '@ember-joinery/ember'
import {
  InspectorHarness,
  pseudoTranslator,
  setupTranslator,
  the,
} from '@ember-joinery/test-support'
import { TestInspector } from 'test-app/tests/helpers/harnesses/components/inspector'

const near = (actual: number, expected: number) => Math.abs(actual - expected) <= 2

const clearCookie = (name: string) => (document.cookie = `${name}=; path=/; max-age=0`)

/** Waits for the browser to tell the inspector its new width. */
const nextFrame = async () => {
  await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
  await settled()
}

/** The pane is a sheet in the compact and the medium layout. */
const isSheetLayout = (layout: InspectorLayout) => layout !== 'expanded'

/** Audits the page in the light theme, then in the dark theme: `.dark` on `<html>`, as apps set it. */
const auditLightAndDark = async () => {
  await a11yAudit()
  const html = document.documentElement
  html.classList.add('dark')
  try {
    await a11yAudit()
  } finally {
    html.classList.remove('dark')
  }
}

module('Integration | components | inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders the content with an open pane after it', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="document" @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /><h1>Report</h1></inspector.Content>
            <inspector.Pane as |pane|>
              <pane.Header><pane.Title>Format</pane.Title></pane.Header>
              <pane.Body>Options</pane.Body>
            </inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector('document')
    await inspector.tagNameOf().should.equal('div')
    await inspector.attributeOf('element', 'data-jn-inspector').should.not.be.null()
    await inspector.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await inspector.attributeOf('element', 'data-state').should.equal('open')
    await inspector.attributeOf('element', 'data-compact').should.be.null()
    await inspector.read('isOpen').should.be.true()
    await inspector.read('isCompact').should.be.false()
    await inspector.read('label').should.equal('Inspector')
    await inspector.read('title').should.equal('Format')
    await inspector.tagNameOf('pane').should.equal('aside')
    await inspector.attributeOf('pane', 'aria-label').should.equal('Inspector')
    await inspector.tagNameOf('titleElement').should.equal('h2')
    // 18rem
    await inspector.read('width').should.equal(288)
    // the content takes the rest
    await the(near(inspector.content.offsetWidth, 1000 - 288)).should.be.true()
    const contentRight = (await inspector.boxOf('content')).right
    // the pane is after it
    await the((await inspector.boxOf('pane')).left).should.not.be.below(contentRight - 1)
    await inspector.styleOf('element', 'display').should.equal('flex')
    await inspector.styleOf('pane', 'border-inline-start-width').should.equal('1px')
    // no resize handle by default
    await inspector.read('separator').should.be.null()
    await inspector.tagNameOf('trigger').should.equal('button')
    await inspector.attributeOf('trigger', 'aria-expanded').should.equal('true')
    await inspector.attributeOf('trigger', 'aria-controls').should.equal(inspector.pane!.id)
    await inspector.textOf('trigger').should.equal('Toggle Inspector')
    await a11yAudit()
  })

  test('uncontrolled: the trigger closes and opens it, and focus leaves a closed pane', async function () {
    const changes: boolean[] = []
    const changed = (open: boolean) => changes.push(open)
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @cookieName={{false}} @onOpenChange={{changed}} as |inspector|>
            <inspector.Content>
              <inspector.Trigger @label="Details" />
              {{if inspector.open "is open" "is closed"}}
              <button type="button" data-test-toggle {{on "click" inspector.toggle}}>Toggle</button>
            </inspector.Content>
            <inspector.Pane @label="Details" class="mine">
              <button type="button" data-test-hide {{on "click" (fn inspector.setOpen false)}}>
                Hide
              </button>
            </inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    await inspector.attributeOf('pane', 'aria-label').should.equal('Details')
    await inspector.classesOf('pane').should.include('mine')
    await inspector.textOf('trigger').should.equal('Details')
    await inspector.hide()
    await inspector.read('isOpen').should.be.false()
    await inspector.read('pane').should.be.null()
    await inspector.textOf('content').should.include('is closed')
    // the content takes the width
    await the(near(inspector.content.offsetWidth, 1000)).should.be.true()
    await inspector.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await inspector.isFocusedAt('trigger').should.be.true()
    await inspector.open()
    await inspector.read('isOpen').should.be.true()
    await inspector.pressToggle()
    await inspector.read('isOpen').should.be.false()
    await inspector.close()
    // close() does nothing to a closed pane
    await the(changes).should.eql([false, true, false])
    await a11yAudit()
  })

  test('@defaultOpen={{false}}, and a controlled @open', async function () {
    class State {
      @tracked open = false
      asked: boolean[] = []
      ask = (open: boolean) => this.asked.push(open)
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="own" @defaultOpen={{false}} @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
          <Inspector
            @name="held"
            @open={{state.open}}
            @onOpenChange={{state.ask}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    await new InspectorHarness('own').read('isOpen').should.be.false()
    const held = new InspectorHarness('held')
    await held.toggle()
    await the(state.asked).should.eql([true])
    // it does not change itself
    await held.read('isOpen').should.be.false()
    state.open = true
    await settled()
    await held.read('isOpen').should.be.true()
  })

  test('the width: --inspector-width, @defaultWidth, @minWidth and @maxWidth', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="variable" @cookieName={{false}} style="--inspector-width: 20rem" as |i|>
            <i.Content>Report</i.Content>
            <i.Pane>Options</i.Pane>
          </Inspector>
          <Inspector
            @name="wide"
            @defaultWidth={{600}}
            @maxWidth={{400}}
            @cookieName={{false}}
            as |i|
          >
            <i.Content>Report</i.Content>
            <i.Pane>Options</i.Pane>
          </Inspector>
          <Inspector
            @name="narrow"
            @defaultWidth={{100}}
            @minWidth={{200}}
            @cookieName={{false}}
            as |i|
          >
            <i.Content>Report</i.Content>
            <i.Pane>Options</i.Pane>
          </Inspector>
        </div>
      </template>,
    )
    await new InspectorHarness('variable').read('width').should.equal(320)
    await new InspectorHarness('wide').read('width').should.equal(400)
    await new InspectorHarness('narrow').read('width').should.equal(200)
  })

  test('@resizable adds a separator that the keyboard moves', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector
            @resizable={{true}}
            @minWidth={{200}}
            @maxWidth={{400}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    await inspector.attributeOf('separator', 'role').should.equal('separator')
    await inspector.attributeOf('separator', 'aria-orientation').should.equal('vertical')
    await inspector.attributeOf('separator', 'aria-label').should.equal('Resize the inspector')
    await inspector.attributeOf('separator', 'aria-controls').should.equal(inspector.pane!.id)
    await inspector.attributeOf('separator', 'aria-valuenow').should.equal('288')
    await inspector.attributeOf('separator', 'aria-valuemin').should.equal('200')
    await inspector.attributeOf('separator', 'aria-valuemax').should.equal('400')
    await inspector.attributeOf('separator', 'tabindex').should.equal('0')
    await inspector.styleOf('separator', 'cursor').should.equal('col-resize')
    const paneLeft = (await inspector.boxOf('pane')).left
    // it is before it
    await the((await inspector.boxOf('separator')).right).should.not.be.above(paneLeft + 1)

    await inspector.pressSeparator('ArrowLeft')
    // the left arrow makes the pane wider
    await inspector.read('width').should.equal(304)
    await inspector.attributeOf('separator', 'aria-valuenow').should.equal('304')
    await inspector.pressSeparator('ArrowRight')
    await inspector.read('width').should.equal(288)
    await inspector.pressSeparator('End')
    // End goes to its maximum
    await inspector.read('width').should.equal(400)
    await inspector.pressSeparator('Home')
    // Home goes to its minimum
    await inspector.read('width').should.equal(200)
    await a11yAudit()
  })

  test('a drag of the main button moves the separator, and another button does not', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @resizable={{true}} @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    const separator = inspector.separator!
    // The browser can't capture the pointer of an event that a test makes.
    separator.setPointerCapture = () => {}
    await triggerEvent(separator, 'pointerdown', { button: 2, clientX: 700 })
    await triggerEvent(separator, 'pointermove', { clientX: 650 })
    await inspector.read('width').should.equal(288)
    await triggerEvent(separator, 'pointerup', { clientX: 650 })

    await triggerEvent(separator, 'pointerdown', { button: 0, clientX: 700 })
    await triggerEvent(separator, 'pointermove', { clientX: 650 })
    await inspector.read('width').should.equal(338)
    await triggerEvent(separator, 'pointerup', { clientX: 650 })
    await triggerEvent(separator, 'pointermove', { clientX: 600 })
    await inspector.read('width').should.equal(338)
  })

  test('compact: a narrow inspector shows the pane in a sheet, closed at the start', async function () {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <Inspector @cookieName={{false}} as |inspector|>
            <inspector.Content>
              <inspector.Trigger />
              {{if inspector.isCompact "narrow" "wide"}}
            </inspector.Content>
            <inspector.Pane @label="Format" as |pane|>
              <pane.Header><pane.Title>Text</pane.Title></pane.Header>
              <pane.Body>Options</pane.Body>
            </inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    // 400px is less than 768px
    await inspector.read('isCompact').should.be.true()
    await inspector.attributeOf('element', 'data-compact').should.not.be.null()
    await inspector.attributeOf('element', 'data-state').should.equal('closed')
    await inspector.read('isOpen').should.be.false()
    await inspector.read('pane').should.be.null()
    await inspector.textOf('content').should.include('narrow')
    await the(near(inspector.content.offsetWidth, 400)).should.be.true()
    await inspector.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await inspector.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')

    await inspector.open()
    await inspector.read('isOpen').should.be.true()
    await inspector.sheet.read('isOpen').should.be.true()
    await inspector.sheet.read('side').should.equal('bottom')
    // the sheet has the name of the pane
    await inspector.sheet.read('label').should.equal('Format')
    await inspector.read('label').should.equal('Format')
    await inspector.read('title').should.equal('Text')
    await inspector.textOf('pane').should.include('Options')
    await a11yAudit()
    await inspector.close()
    await inspector.read('isOpen').should.be.false()
    // focus returns to the trigger
    await inspector.isFocusedAt('trigger').should.be.true()
  })

  test('compact: @compactSide and @compactBreakpoint', async function () {
    await render(
      <template>
        <div style="width: 400px; height: 300px">
          <Inspector @name="side" @compactSide="right" @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
          <Inspector @name="small" @compactBreakpoint={{300}} @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const side = new InspectorHarness('side')
    await side.open()
    await side.sheet.read('side').should.equal('right')
    await side.close()
    // 400px is not less than 300px
    await new InspectorHarness('small').read('isCompact').should.be.false()
  })

  test('@keyboardShortcut toggles it with Ctrl+Alt and the key', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @name="keyed" @keyboardShortcut="i" @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
          <Inspector @name="plain" @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const keyed = new TestInspector('keyed')
    await keyed.pressOnPage('I', { ctrlKey: true })
    // not without Alt
    await keyed.read('isOpen').should.be.true()
    await keyed.pressOnPage('I', { ctrlKey: true, altKey: true })
    await keyed.read('isOpen').should.be.false()
    await keyed.pressOnPage('I', { metaKey: true, altKey: true })
    await keyed.read('isOpen').should.be.true()
    // no shortcut by default
    await new InspectorHarness('plain').read('isOpen').should.be.true()
  })

  test('it keeps the open state and the width in a cookie', async function () {
    clearCookie('inspector_state')
    clearCookie('format_pane')
    await the(inspectorStateFromCookie()).should.eql({})
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @resizable={{true}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new InspectorHarness()
    // nothing is kept before a change
    await the(inspectorStateFromCookie()).should.eql({})
    await inspector.pressSeparator('End')
    await the(inspectorStateFromCookie()).should.eql({ open: true, width: 480 })
    await inspector.close()
    await the(inspectorStateFromCookie()).should.eql({ open: false, width: 480 })

    const saved = inspectorStateFromCookie()
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector
            @defaultOpen={{saved.open}}
            @defaultWidth={{saved.width}}
            @cookieName="format_pane"
            as |inspector|
          >
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    // a new inspector starts from what the cookie has
    await inspector.read('isOpen').should.be.false()
    await inspector.open()
    await inspector.read('width').should.equal(480)
    await the(inspectorStateFromCookie('format_pane').open).should.be.true()
    // each name is its own cookie
    await the(inspectorStateFromCookie().open).should.be.false()

    document.cookie = 'format_pane=not%20json; path=/'
    // a bad cookie reads as nothing
    await the(inspectorStateFromCookie('format_pane')).should.eql({})
    document.cookie = 'format_pane=null; path=/'
    await the(inspectorStateFromCookie('format_pane')).should.eql({})
    clearCookie('inspector_state')
    clearCookie('format_pane')
  })

  test('@material makes the pane a material', async function () {
    await render(
      <template>
        <div style="width: 1000px; height: 300px">
          <Inspector @cookieName={{false}} as |inspector|>
            <inspector.Content>Report</inspector.Content>
            <inspector.Pane @material={{true}}>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    await new InspectorHarness().classesOf('pane').should.include('jn-material')
    await new InspectorHarness().attributeOf('pane', 'data-material').should.equal('sidebar')
  })

  test('right to left, the pane is on the left, and the arrows swap', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 1000px; height: 300px">
            <Inspector @resizable={{true}} @cookieName={{false}} as |inspector|>
              <inspector.Content><inspector.Trigger />المحتوى</inspector.Content>
              <inspector.Pane>خيارات</inspector.Pane>
            </Inspector>
          </div>
        </DirectionProvider>
      </template>,
    )
    const inspector = new InspectorHarness()
    const contentLeft = (await inspector.boxOf('content')).left
    // it is on the left
    await the((await inspector.boxOf('pane')).right).should.not.be.above(contentLeft + 1)
    await inspector.pressSeparator('ArrowRight')
    // the right arrow makes the pane wider
    await inspector.read('width').should.equal(304)
    await a11yAudit()
  })

  test('two breakpoints: a sheet from the bottom, a sheet from the side, and a pane', async function () {
    const layouts: InspectorLayout[] = []
    const changed = (layout: InspectorLayout) => layouts.push(layout)
    await render(
      <template>
        <div data-test-box style="width: 400px; height: 300px">
          <Inspector
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @onLayoutChange={{changed}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content>
              <inspector.Trigger @label="Plan" />
              <span>{{inspector.layout}}</span>
            </inspector.Content>
            <inspector.Pane @label="Plan">Links</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    const content = inspector.content
    // 400px is less than 600px
    await inspector.read('layout').should.equal('compact')
    await inspector.attributeOf('element', 'data-layout').should.equal('compact')
    await inspector.attributeOf('element', 'data-compact').should.not.be.null()
    await inspector.read('isCompact').should.be.true()
    await inspector.read('isSheet').should.be.true()
    // the inspector yields its layout
    await inspector.textOf(content).should.include('compact')
    await inspector.open()
    await inspector.sheet.read('side').should.equal('bottom')
    await inspector.close()

    inspector.box.style.width = '800px'
    await nextFrame()
    // 800px is from 600px and less than 1024px
    await inspector.read('layout').should.equal('medium')
    await inspector.attributeOf('element', 'data-layout').should.equal('medium')
    await inspector.attributeOf('element', 'data-compact').should.be.null()
    await inspector.read('isCompact').should.be.false()
    // the pane is still a sheet
    await inspector.read('isSheet').should.be.true()
    // closed at the start, as a compact sheet
    await inspector.read('isOpen').should.be.false()
    await inspector.read('pane').should.be.null()
    await inspector.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await inspector.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')
    await inspector.open()
    // it comes from the inline end
    await inspector.sheet.read('side').should.equal('right')
    await inspector.read('label').should.equal('Plan')
    await inspector.textOf('pane').should.include('Links')
    await auditLightAndDark()
    await inspector.close()
    // focus returns to the trigger
    await inspector.isFocusedAt('trigger').should.be.true()

    inspector.box.style.width = '1200px'
    await nextFrame()
    // 1200px is from 1024px
    await inspector.read('layout').should.equal('expanded')
    await inspector.read('isSheet').should.be.false()
    // the pane beside the content is open at the start
    await inspector.read('isOpen').should.be.true()
    await inspector.tagNameOf('pane').should.equal('aside')
    await inspector.attributeOf('pane', 'data-jn-inspector-pane').should.equal('inline')
    await inspector.attributeOf('trigger', 'aria-controls').should.equal(inspector.pane!.id)
    await inspector.attributeOf('trigger', 'aria-haspopup').should.be.null()
    // the content stays in the page
    await inspector.read('content').should.equal(content)
    await the(layouts).should.eql(['compact', 'medium', 'expanded'])
    await auditLightAndDark()
  })

  test('without @expandedBreakpoint, an inspector has no medium layout', async function () {
    await render(
      <template>
        <div style="width: 700px; height: 300px">
          <Inspector @compactBreakpoint={{600}} @cookieName={{false}} as |inspector|>
            <inspector.Content><inspector.Trigger /></inspector.Content>
            <inspector.Pane>Options</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    // from 600px, as one breakpoint gives
    await inspector.read('layout').should.equal('expanded')
    await inspector.read('isSheet').should.be.false()
    await inspector.tagNameOf('pane').should.equal('aside')
    await a11yAudit()
  })

  test('the app shows chips in place of a closed sheet, and a chip opens it', async function () {
    await render(
      <template>
        <div style="width: 800px; height: 300px">
          <Inspector
            @compactBreakpoint={{600}}
            @expandedBreakpoint={{1024}}
            @cookieName={{false}}
            as |inspector|
          >
            <inspector.Content>
              {{#if (isSheetLayout inspector.layout)}}
                <button type="button" data-test-chip {{on "click" (fn inspector.setOpen true)}}>
                  #142
                </button>
              {{/if}}
            </inspector.Content>
            <inspector.Pane @label="Plan">Issue #142</inspector.Pane>
          </Inspector>
        </div>
      </template>,
    )
    const inspector = new TestInspector()
    await inspector.pressChip()
    await inspector.read('isOpen').should.be.true()
    await inspector.sheet.read('side').should.equal('right')
    await inspector.textOf('pane').should.include('Issue #142')
    await a11yAudit()
    await inspector.close()
    // focus returns to the chip
    await inspector.isFocusedAt('chip').should.be.true()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      await render(
        <template>
          <div style="width: 1000px; height: 300px">
            <Inspector @resizable={{true}} @cookieName={{false}} as |inspector|>
              <inspector.Content><inspector.Trigger />⟦content⟧</inspector.Content>
              <inspector.Pane>⟦pane⟧</inspector.Pane>
            </Inspector>
          </div>
          <div style="width: 400px; height: 300px">
            <Inspector @name="narrow" @cookieName={{false}} as |inspector|>
              <inspector.Content><inspector.Trigger />⟦content⟧</inspector.Content>
              <inspector.Pane>⟦pane⟧</inspector.Pane>
            </Inspector>
          </div>
        </template>,
      )
      await new InspectorHarness('narrow').open()
      await the(unlocalized()).should.eql([])
    })
  })
})
