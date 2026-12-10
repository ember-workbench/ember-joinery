import { module, test } from 'qunit'
import { visit } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import * as ember from '@ember-joinery/ember'
import * as testSupport from '@ember-joinery/test-support'
import {
  ButtonHarness,
  CameraControlsHarness,
  IconHarness,
  KeyComboHarness,
  isInTopLayer,
  placementOf,
  pressEscape,
  the,
} from '@ember-joinery/test-support'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import { SceneHarness } from '@ember-joinery/scene/test-support'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import { MaskedInputHarness, PhoneInputHarness } from '@ember-joinery/maskito/test-support'
import { DisclosureHarness, PageHarness, TipHarness } from '../helpers/harnesses'

/** Every cascade layer the page's style sheets declare, in order. */
function declaredLayers() {
  const layers = []
  const walk = rules => {
    for (const rule of rules) {
      if (rule instanceof CSSLayerStatementRule) layers.push(...rule.nameList)
      else if (rule instanceof CSSLayerBlockRule) {
        layers.push(rule.name)
        walk(rule.cssRules)
      }
    }
  }
  for (const sheet of document.styleSheets) {
    // Cross-origin sheets (a font service, say) can't be read; Joinery's never are.
    let rules
    try {
      rules = sheet.cssRules
    } catch {
      continue
    }
    walk(rules)
  }
  return layers
}

module('Acceptance | smoke', function (hooks) {
  setupApplicationTest(hooks)

  test('the v2 addons work in a classic ember-cli build', async function () {
    await visit('/')

    await new PageHarness().textOf('heading').should.equal('Joinery in a classic app')
    // @ember-joinery/ember imports
    await the(typeof ember).should.equal('object')
    // @ember-joinery/test-support imports
    await the(typeof testSupport).should.equal('object')
    // joinery.css is bundled and loaded
    await the(declaredLayers()).should.include('joinery')

    await a11yAudit()
  })

  test('the primitives work in a classic ember-cli build', async function () {
    await visit('/')
    await new KeyComboHarness('search').read('keys').should.eql(['Ctrl', 'K'])

    const disclosure = new DisclosureHarness()
    await disclosure.tagNameOf('trigger').should.equal('button')
    await disclosure.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await disclosure.locate('content').should.be.absent()

    await disclosure.toggle()
    await disclosure.attributeOf('trigger', 'aria-expanded').should.equal('true')
    await disclosure.textOf('content').should.equal('The primitives work here too.')
    await disclosure.attributeOf('trigger', 'aria-controls').should.equal(disclosure.content.id)

    await disclosure.toggle()
    // Presence let it go
    await disclosure.locate('content').should.be.absent()
    await a11yAudit()
  })

  test('the layering primitives work in a classic ember-cli build', async function () {
    await visit('/')
    const tip = new TipHarness()
    await tip.open()
    // in the top layer
    await the(isInTopLayer(tip.content)).should.be.true()
    // anchored below its button
    await the(placementOf(tip.content).side).should.equal('bottom')

    await pressEscape()
    // Escape closed it
    await tip.locate('content').should.be.absent()
    await a11yAudit()
  })

  test('a Joinery Button renders and works in a classic build, styled by joinery.css', async function () {
    await visit('/')
    const save = new ButtonHarness('save')
    await save.tagNameOf().should.equal('button')
    await save.classesOf().should.include('jn-button')
    await save.read('variant').should.equal('outline')
    // Nova's h-8
    await save.styleOf('element', 'height').should.equal('32px')
    // tokens.css's --radius
    await save.styleOf('element', 'border-top-left-radius').should.equal('10px')
    let clicked = false
    save.element.addEventListener('click', () => (clicked = true), { once: true })
    await save.click()
    await the(clicked).should.be.true()

    const up = new ButtonHarness('up')
    await up.read('label').should.equal('Back to top')
    // its lucide icon
    await up.find(IconHarness).read('isDecorative').should.be.true()
    await the(up.find(IconHarness).element.namespaceURI).should.equal('http://www.w3.org/2000/svg')
    await a11yAudit()
  })

  module('an add-on', function (hooks) {
    const clipboard = setupClipboard(hooks)

    test('a Code Block from @ember-joinery/code-block, with Shiki loaded on demand', async function () {
      await visit('/')
      const block = new CodeBlockHarness('install')
      await block.read('code').should.equal('pnpm add @ember-joinery/code-block')
      // ember-auto-import split out Shiki and the bash grammar
      await block.read('isHighlighted').should.be.true()
      await block.styleOf('element', 'border-top-left-radius').should.equal('10px')
      await block.copy()
      await the(clipboard.text).should.equal('pnpm add @ember-joinery/code-block')
      await a11yAudit()
    })
  })

  test('a Joinery Carousel, on Embla, moves between its slides here', async function () {
    await visit('/')
    const carousel = new CarouselHarness('slides')
    // joinery.css styles it
    await carousel.styleOf('content', 'overflow').should.equal('hidden')
    await carousel.read('slideTexts').should.eql(['One', 'Two', 'Three'])
    await carousel.read('slidesInView').should.eql([0])
    await carousel.scrollNext()
    // Embla moved it
    await carousel.read('slidesInView').should.eql([1])
    await carousel.press('ArrowRight')
    await carousel.read('slidesInView').should.eql([2])
    await carousel.read('canScrollNext').should.be.false()
    await a11yAudit()
  })

  test('a Joinery Scene, on Three.js, follows its CameraControls here', async function () {
    await visit('/')
    const camera = new CameraControlsHarness('model')
    const scene = new SceneHarness('model')
    // it draws, or it says it cannot
    await the(scene.isAvailable || scene.hasFallback).should.be.true()
    await camera.press('ArrowRight')
    await the(camera.state.azimuth).should.equal(45)
    await camera.choosePreset('top')
    await the(camera.state.elevation).should.equal(90)
    await a11yAudit()
  })

  test('a Joinery FileUpload, on ember-file-upload, takes and lists files here', async function () {
    await visit('/')
    const attachments = new FileUploadHarness('attachments')
    // joinery.css styles it
    await attachments.styleOf('dropzone', 'border-top-style').should.equal('dashed')
    await attachments.select(new File(['%PDF'], 'cv.pdf', { type: 'application/pdf' }))
    await attachments.drop(new File(['…'], 'notes.txt', { type: 'text/plain' }))
    // ember-file-upload's queue took them
    await attachments.read('files').should.eql(['cv.pdf', 'notes.txt'])
    await attachments.remove('cv.pdf')
    await attachments.read('files').should.eql(['notes.txt'])
    await a11yAudit()
  })

  test('a Joinery data table, on TanStack Table, sorts its rows here', async function () {
    await visit('/')
    const fruit = new DataTableHarness('fruit')
    await fruit.read('column', 'name').should.eql(['Cherry', 'Apple', 'Banana'])
    // it is Joinery's Table
    await fruit.table.classesOf().should.include('jn-table')
    await fruit.sort('name')
    // aria-sort says so
    await fruit.read('sortOf', 'name').should.equal('ascending')
    // table-core sorted it
    await fruit.read('column', 'name').should.eql(['Apple', 'Banana', 'Cherry'])
    await fruit.sort('name')
    await fruit.read('column', 'name').should.eql(['Cherry', 'Banana', 'Apple'])
    await a11yAudit()
  })

  test('a Joinery RichTextEditor, on Tiptap, formats its document here', async function () {
    await visit('/')
    const notes = new RichTextEditorHarness('notes')
    // joinery.css styles it
    await notes.styleOf('toolbar', 'border-bottom-width').should.equal('1px')
    // Tiptap's StarterKit read it
    await notes.read('html').should.equal('<p>Shipping today</p>')
    await notes.selectAll()
    await notes.press('bold')
    await notes.read('isActive', 'bold').should.be.true()
    await notes.read('html').should.equal('<p><strong>Shipping today</strong></p>')
    await notes.setBlockType('Heading 2')
    // its text style menu works
    await notes.read('blockType').should.equal('Heading 2')
    await a11yAudit()
  })

  test('a Joinery DatePicker, on ember-power-calendar, opens and chooses a day here', async function () {
    await visit('/')
    const due = new DatePickerHarness('due')
    await due.read('text').should.equal('March 4, 2026')
    // joinery.css styles it
    await due.styleOf('trigger', 'border-top-style').should.equal('solid')
    await due.open()
    // ember-power-calendar's calendar
    await due.calendar.read('month').should.equal('March 2026')
    await due.calendar.read('focusedDay').should.equal('2026-03-04')
    await due.calendar.pressKey('ArrowRight')
    await due.calendar.read('focusedDay').should.equal('2026-03-05')
    await due.select('2026-04-10')
    await due.read('text').should.equal('April 10, 2026')
    await due.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a Joinery MaskedInput and PhoneInput, on Maskito, mask what is typed here', async function () {
    await visit('/')
    const date = new MaskedInputHarness('date')
    // joinery.css styles it
    await date.styleOf('control', 'height').should.equal('32px')
    await date.typeText('31122024')
    // @maskito/kit's date mask shaped it
    await date.read('value').should.equal('31/12/2024')

    const phone = new PhoneInputHarness('phone')
    await phone.read('country').should.equal('GB')
    await phone.typeText('7400123456')
    // @maskito/phone's mask shaped it
    await phone.read('value').should.equal('+44 7400 123456')
    await phone.selectCountry('FR')
    // and its country picker, a Select, chose another
    await phone.read('country').should.equal('FR')
    await a11yAudit()
  })
})
