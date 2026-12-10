import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array, hash } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type { Editor, JSONContent } from '@tiptap/core'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Field, FieldDescription, FieldLabel } from '@ember-joinery/ember'
import { tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { RichTextEditor, toPlainText, type RichTextValue } from '@ember-joinery/tiptap'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import { EditorHarness } from 'test-app/tests/helpers/harnesses/components/rich-text-editor'

/** What a test changes between renders, and what the editor sent. */
class State {
  @tracked value: RichTextValue | undefined = undefined
  @tracked disabled = false
  @tracked readonly = false
  @tracked invalid = false
  sent: RichTextValue[] = []
  onValueChange = (value: RichTextValue) => {
    this.sent.push(value)
  }
  /** Controlled: keeps what the editor sends, as an app's tracked property does. */
  keep = (value: RichTextValue) => {
    this.sent.push(value)
    this.value = value
  }
}

const ALL_TOOLS = [
  'block-type',
  'bold',
  'italic',
  'underline',
  'strike',
  'code',
  'bullet-list',
  'ordered-list',
  'blockquote',
  'code-block',
  'undo',
  'redo',
]

const isApple = /Mac|iP(hone|[oa]d)/.test(navigator.platform)
const MOD = isApple ? 'Meta' : 'Control'

module('Integration | components | rich-text-editor', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders an Input Group with a toolbar addon above a textbox', async function () {
    await render(<template><RichTextEditor @name="body" @label="Body" class="custom" /></template>)
    const body = new EditorHarness('body')

    await body.classesOf('element').should.include('jn-rich-text-editor')
    await body.classesOf('element').should.include('jn-input-group')
    await body.classesOf('element').should.include('group/input-group')
    // ...attributes adds a class
    await body.classesOf('element').should.include('custom')
    await body.attributeOf('element', 'data-slot').should.equal('rich-text-editor')
    await body.attributeOf('element', 'data-test-jn').should.equal('rich-text-editor')
    await body.attributeOf('element', 'data-test-jn-name').should.equal('body')

    await body.attributeOf('toolbar', 'role').should.equal('toolbar')
    await body.attributeOf('toolbar', 'aria-label').should.equal('Formatting')
    await body.attributeOf('toolbar', 'aria-orientation').should.equal('horizontal')
    await body.attributeOf('toolbar', 'aria-controls').should.equal(body.content.id)
    await body.attributeOf('toolbar', 'data-slot').should.equal('rich-text-editor-toolbar')
    await body.attributeOf('toolbar', 'data-align').should.equal('block-start')
    await body.classesOf('toolbar').should.include('jn-input-group-addon')
    await body.classesOf('toolbar').should.include('jn-input-group-addon-align-block-start')
    await body.classesOf('toolbar').should.include('border-b')

    await body.attributeOf('content', 'role').should.equal('textbox')
    await body.attributeOf('content', 'aria-multiline').should.equal('true')
    await body.attributeOf('content', 'aria-label').should.equal('Body')
    await body.attributeOf('content', 'contenteditable').should.equal('true')
    await body.attributeOf('content', 'data-slot').should.equal('input-group-control')
    await body.classesOf('content').should.include('jn-rich-text-editor-document')
    await body.attributeOf('contentBox', 'data-slot').should.equal('rich-text-editor-content')
    await body.classesOf('contentBox').should.include('jn-input-group-textarea')
    await body.classesOf('contentBox').should.include('jn-textarea')

    // every control, in its groups
    await body.read('tools').should.eql(ALL_TOOLS)
    // a Separator between each two groups
    await body.read('separators').should.equal(3)
    await body.attributeOf('separator', 'data-orientation').should.equal('vertical')
    await a11yAudit()
  })

  test("the style sheet styles it as shadcn's input group, toggles and buttons", async function () {
    await render(<template><RichTextEditor @label="Body" style="width: 640px" /></template>)
    const body = new EditorHarness()
    // the group's border
    await body.styleOf('element', 'border-top-width').should.equal('1px')
    // the toolbar sits above the document
    await body.styleOf('element', 'flex-direction').should.equal('column')
    await body.styleOf('toolbar', 'border-bottom-width').should.equal('1px')
    await body.styleOf('toolbar', 'flex-wrap').should.equal('wrap')
    // a small toggle (Nova's h-7)
    await body.styleOf(body.tool('bold'), 'height').should.equal('28px')
    // an icon-sm button
    await body.styleOf(body.tool('undo'), 'width').should.equal('28px')
    // a sm button
    await body.styleOf(body.tool('block-type'), 'height').should.equal('28px')
    // spaces and line breaks show as typed
    await the(['pre-wrap', 'break-spaces']).should.include(
      await body.styleOf('content', 'white-space'),
    )
    // the document's box is a textarea's (min-h-16)
    await body.styleOf('contentBox', 'min-height').should.equal('64px')
    await body.styleOf('element', 'box-shadow').should.equal('none')
    await body.focus()
    // the group's focus ring, while the document has focus
    await body.styleOf('element', 'box-shadow').should.not.equal('none')
    await a11yAudit()
  })

  test('it stores HTML, and an empty document as an empty string', async function () {
    const state = new State()
    await render(
      <template>
        <RichTextEditor
          @label="Body"
          @defaultValue="<p>Hello</p>"
          @onValueChange={{state.onValueChange}}
        />
      </template>,
    )
    const body = new RichTextEditorHarness()
    // it starts with @defaultValue
    await body.read('html').should.equal('<p>Hello</p>')
    await body.read('text').should.equal('Hello')

    await body.typeText(' world')
    await the(state.sent).should.eql(['<p>Hello world</p>'])

    await body.setContent('')
    // an empty document stores ""
    await the(state.sent.at(-1)).should.equal('')
    await body.read('isEmpty').should.be.true()

    await body.setContent('<ul><li><p>One</p></li></ul>')
    // the empty paragraph after a last list is not stored
    await the(state.sent.at(-1)).should.equal('<ul><li><p>One</p></li></ul>')
    await a11yAudit()
  })

  test('with @output="json" it stores Tiptap\'s JSON, and an empty document as null', async function () {
    const state = new State()
    await render(
      <template>
        <RichTextEditor @label="Body" @output="json" @onValueChange={{state.onValueChange}} />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.typeText('Looks good')
    await the(state.sent.at(-1)).should.eql({
      type: 'doc',
      content: [{ type: 'paragraph', content: [{ type: 'text', text: 'Looks good' }] }],
    })
    await body.setContent('')
    await the(state.sent.at(-1)).should.be.null()
    await a11yAudit()
  })

  test('controlled, a new @value replaces the document without a change; its own value back changes nothing', async function () {
    const state = new State()
    state.value = '<p>First</p>'
    await render(
      <template>
        <RichTextEditor @label="Body" @value={{state.value}} @onValueChange={{state.keep}} />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.read('html').should.equal('<p>First</p>')

    await body.moveCursor('end')
    await body.typeText('!')
    await the(state.sent).should.eql(['<p>First!</p>'])
    await the(state.value).should.equal('<p>First!</p>')
    // its own value, back, leaves the document be
    await body.read('html').should.equal('<p>First!</p>')

    state.value = '<h2>Reset</h2>'
    await rerender()
    // a value from outside replaces it
    await body.read('html').should.equal('<h2>Reset</h2>')
    // ...without a change
    await the(state.sent).should.have.length(1)

    state.value = ''
    await rerender()
    await body.read('isEmpty').should.be.true()
    await a11yAudit()
  })

  test('the toggles turn marks and blocks on and off, and read them at the cursor', async function () {
    const state = new State()
    await render(
      <template>
        <RichTextEditor
          @label="Body"
          @defaultValue="<p>Shipping today</p>"
          @onValueChange={{state.onValueChange}}
        />
      </template>,
    )
    const body = new RichTextEditorHarness()
    const bold = body.tool('bold')
    await body.attributeOf(bold, 'aria-pressed').should.equal('false')
    await body.attributeOf(bold, 'data-state').should.equal('off')
    await body.attributeOf(bold, 'aria-label').should.equal('Bold')
    await body.attributeOf(bold, 'aria-keyshortcuts').should.equal(`${MOD}+B`)
    await body.classesOf(bold).should.include('jn-toggle-group-item')
    await body.classesOf(bold).should.include('jn-toggle')
    await body.classesOf(bold).should.include('jn-toggle-size-sm')

    await body.selectAll()
    await body.press('bold')
    // bold
    await body.read('isActive', 'bold').should.be.true()
    await body.attributeOf(bold, 'data-state').should.equal('on')
    await the(state.sent.at(-1)).should.equal('<p><strong>Shipping today</strong></p>')
    // a press keeps the document focused, with its selection
    await body.read('isFocused').should.be.true()

    await body.press('italic')
    await body.press('underline')
    await body.press('strike')
    await body.read('active').should.eql(['bold', 'italic', 'underline', 'strike'])
    await body
      .read('html')
      .should.equal('<p><strong><em><s><u>Shipping today</u></s></em></strong></p>')
    await body.press('bold')
    await body.read('isActive', 'bold').should.be.false()

    await body.press('bullet-list')
    await body.moveCursor('start')
    // a bulleted list, at the cursor
    await body.read('isActive', 'bullet-list').should.be.true()
    await body
      .read('html')
      .should.equal('<ul><li><p><em><s><u>Shipping today</u></s></em></p></li></ul>')
    await body.press('ordered-list')
    // one list at a time
    await the(body.active.filter(tool => tool.endsWith('list'))).should.eql(['ordered-list'])
    await body.press('ordered-list')
    await body.press('blockquote')
    // a quote
    await body.read('isActive', 'blockquote').should.be.true()
    await body.press('blockquote')

    await body.setContent('<p>let x</p>')
    await body.selectAll()
    await body.press('code')
    await body.read('html').should.equal('<p><code>let x</code></p>')
    await body.press('code')
    await body.press('code-block')
    await body.read('html').should.equal('<pre><code>let x</code></pre>')
    await body.moveCursor('start')
    // a code block, at the cursor
    await body.read('isActive', 'code-block').should.be.true()
    // a code block has no text style
    await body.read('blockType').should.equal('Text style')
    await a11yAudit()
  })

  test('undo and redo, aria-disabled with nothing to undo or redo', async function () {
    await render(<template><RichTextEditor @label="Body" /></template>)
    const body = new EditorHarness()
    // nothing to undo yet
    await body.read('isToolDisabled', 'undo').should.be.true()
    await body.attributeOf(body.tool('undo'), 'aria-disabled').should.equal('true')
    await body.read('isToolNativelyDisabled', 'undo').should.be.false()
    await body.read('isToolDisabled', 'redo').should.be.true()

    await body.typeText('Draft')
    await body.read('isToolDisabled', 'undo').should.be.false()
    await body.attributeOf(body.tool('undo'), 'aria-disabled').should.be.null()
    await body.press('undo')
    await body.read('isEmpty').should.be.true()
    await body.read('isToolDisabled', 'redo').should.be.false()
    await body.press('redo')
    await body.read('text').should.equal('Draft')

    await body.press('redo')
    // a press with nothing to redo does nothing
    await body.read('text').should.equal('Draft')
    await a11yAudit()
  })

  test('the text style menu sets a paragraph or a heading, and shows the one at the cursor', async function () {
    await render(
      <template>
        <RichTextEditor @label="Body" @defaultValue="<p>Release notes</p>" />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.read('blockType').should.equal('Paragraph')
    await body
      .attributeOf(body.tool('block-type'), 'aria-label')
      .should.equal('Text style: Paragraph')

    await body.read('blockTypes').should.eql(['Paragraph', 'Heading 1', 'Heading 2', 'Heading 3'])
    await body.moveCursor('end')
    await body.setBlockType('Heading 2')
    await body.read('html').should.equal('<h2>Release notes</h2>')
    await body.read('blockType').should.equal('Heading 2')
    await body
      .attributeOf(body.tool('block-type'), 'aria-label')
      .should.equal('Text style: Heading 2')
    // after a choice, focus goes back to the document
    await body.read('isFocused').should.be.true()

    const menu = body.blockTypeMenu
    await menu.open()
    // the menu checks the style at the cursor
    await menu.read('isChecked', 'Heading 2').should.be.true()
    await menu.read('shortcut', 'Heading 2').should.equal(isApple ? '⌘⌥2' : 'CtrlAlt2')
    await menu.pressEscape()
    // Escape sends focus back to the trigger
    await body.isFocusedAt(body.tool('block-type')).should.be.true()

    await body.setBlockType('Paragraph')
    await body.read('html').should.equal('<p>Release notes</p>')

    await body.setContent('<p>One</p><p>Two</p>')
    await body.selectAll()
    await body.setBlockType('Heading 3')
    // it styles every block selected
    await body.read('html').should.equal('<h3>One</h3><h3>Two</h3>')
    await body.selectAll()
    // and shows the style they share
    await body.read('blockType').should.equal('Heading 3')
    await body.setContent('<h3>One</h3><p>Two</p>')
    await body.selectAll()
    // blocks of two styles show none
    await body.read('blockType').should.equal('Text style')
    await a11yAudit()
  })

  test('@headingLevels picks the headings the menu offers', async function () {
    await render(
      <template><RichTextEditor @label="Body" @headingLevels={{array 2 3 4}} /></template>,
    )
    const body = new RichTextEditorHarness()
    await body.read('blockTypes').should.eql(['Paragraph', 'Heading 2', 'Heading 3', 'Heading 4'])
    await body.setBlockType('Heading 4')
    await body.read('blockType').should.equal('Heading 4')
    await body.setContent('<h1>Pasted</h1>')
    // a level it does not offer is still named
    await body.read('blockType').should.equal('Heading 1')
    await a11yAudit()
  })

  test("WAI-ARIA's toolbar pattern: one tab stop, the arrow keys, Home and End", async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <RichTextEditor @label="Body" @defaultValue="<p>Hello</p>" />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await new FixtureHarness('before').locate().click()
    await tab()
    // Tab enters on the first control
    await body.read('focusedTool').should.equal('block-type')

    await body.pressKey('ArrowRight')
    // the arrows cross from group to group
    await body.read('focusedTool').should.equal('bold')
    await body.pressKey('ArrowRight')
    await body.read('focusedTool').should.equal('italic')
    await body.pressKey('End')
    await body.read('focusedTool').should.equal('redo')
    await body.pressKey('ArrowRight')
    // and wrap round
    await body.read('focusedTool').should.equal('block-type')
    await body.pressKey('ArrowLeft')
    await body.read('focusedTool').should.equal('redo')
    await body.pressKey('Home')
    await body.read('focusedTool').should.equal('block-type')

    await body.focusTool('italic')
    // the tab stop follows focus
    await body.read('tabStop').should.equal('italic')
    await tab()
    // Tab leaves the toolbar for the document
    await body.read('isFocused').should.be.true()
    await tab({ shift: true })
    // and Shift+Tab comes back to where it was
    await body.read('focusedTool').should.equal('italic')

    await body.selectAll()
    await body.focusTool('bold')
    await body.read('focusedTool').should.equal('bold')
    // Space or Enter on a focused button is a click, which a test sends as one.
    await body.locate(body.tool('bold')).click()
    // a toggle pressed from the toolbar keeps focus
    await body.read('focusedTool').should.equal('bold')
    // and applies to the selection
    await body.read('isActive', 'bold').should.be.true()
    await body.read('html').should.equal('<p><strong>Hello</strong></p>')
    await a11yAudit()
  })

  test("the keyboard shortcuts are Tiptap's, and the toggles follow them", async function () {
    await render(
      <template>
        <RichTextEditor @label="Body" @defaultValue="<p>Hi</p>" />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.selectAll()
    await body.pressShortcut('b')
    await body.read('isActive', 'bold').should.be.true()
    await body.pressShortcut('i')
    await body.read('isActive', 'italic').should.be.true()
    await body.pressShortcut('z')
    // undo
    await body.read('isActive', 'italic').should.be.false()
    await body.read('toolShortcut', 'strike').should.equal(`${MOD}+Shift+S`)
    await body.read('toolShortcut', 'redo').should.equal(`${MOD}+Shift+Z`)
    await a11yAudit()
  })

  test('each control has a tooltip with its name and shortcut, and a toggle keeps its state under it', async function () {
    await render(
      <template>
        <RichTextEditor @label="Body" @defaultValue="<p><strong>Hi</strong></p>" />
      </template>,
    )
    const body = new EditorHarness()
    await body.moveCursor('end')
    await body.read('isActive', 'bold').should.be.true()

    await body.hoverTool('bold')
    await body.read('tooltip', 'bold').should.equal(isApple ? 'Bold ⌘ B' : 'Bold Ctrl B')
    // the toggle's state, not the tooltip's
    await body.attributeOf(body.tool('bold'), 'data-state').should.equal('on')
    await body.attributeOf(body.tool('bold'), 'aria-pressed').should.equal('true')
    await body.read('tooltipKeys').should.have.length(2)
    await body.unhoverTool('bold')
    await body.read('tooltip', 'bold').should.equal('')
    await body.attributeOf(body.tool('bold'), 'data-state').should.equal('on')

    await body.hoverTool('undo')
    await body.read('tooltip', 'undo').should.equal(isApple ? 'Undo ⌘ Z' : 'Undo Ctrl Z')
    await body.unhoverTool('undo')
    await a11yAudit()
  })

  test('@toolbar picks the controls; false hides the toolbar', async function () {
    const tools = ['bold', 'italic', 'bullet-list'] as const
    await render(
      <template>
        <RichTextEditor @name="comment" @label="Comment" @toolbar={{tools}} />
        <RichTextEditor @name="plain" @label="Plain" @toolbar={{false}} />
      </template>,
    )
    const comment = new RichTextEditorHarness('comment')
    await comment.read('tools').should.eql(['bold', 'italic', 'bullet-list'])
    await comment.read('separators').should.equal(1)

    const plain = new RichTextEditorHarness('plain')
    await plain.read('toolbar').should.be.null()
    await plain.read('tools').should.eql([])
    await plain.styleOf('element', 'flex-direction').should.equal('column')
    // it still grows
    await the((await plain.boxOf()).height).should.be.above(32)
    await a11yAudit()
  })

  test('disabled, it can neither be edited nor focused, and its toolbar is disabled', async function () {
    const state = new State()
    state.disabled = true
    await render(
      <template>
        <RichTextEditor @label="Body" @defaultValue="<p>Hi</p>" @disabled={{state.disabled}} />
      </template>,
    )
    const body = new EditorHarness()
    await body.read('isDisabled').should.be.true()
    await body.read('isEditable').should.be.false()
    await body.attributeOf('element', 'data-disabled').should.equal('true')
    // each control is disabled
    for (const tool of body.tools) await body.read('isToolDisabled', tool).should.be.true()
    await body.read('isToolNativelyDisabled', 'bold').should.be.true()
    // Tab skips the toolbar
    await body.attributeOf('toolbar', 'tabindex').should.equal('-1')
    await body.styleOf('element', 'opacity').should.equal('0.5')

    state.disabled = false
    await rerender()
    await body.read('isDisabled').should.be.false()
    await body.read('isEditable').should.be.true()
    await body.read('isToolNativelyDisabled', 'bold').should.be.false()
    await a11yAudit()
  })

  test('read-only, it shows the document without a toolbar', async function () {
    const state = new State()
    state.readonly = true
    await render(
      <template>
        <RichTextEditor @label="Body" @defaultValue="<p>Hi</p>" @readonly={{state.readonly}} />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.read('isReadonly').should.be.true()
    await body.read('isEditable').should.be.false()
    await body.read('toolbar').should.be.null()

    state.readonly = false
    await rerender()
    await body.read('isEditable').should.be.true()
    await body.read('tools').should.eql(ALL_TOOLS)
    await a11yAudit()
  })

  test('a FieldLabel names it, a press on the label focuses it, and @describedBy describes it', async function () {
    await render(
      <template>
        <Field>
          <FieldLabel for="post-body">Body</FieldLabel>
          <RichTextEditor @id="post-body" @describedBy="post-body-hint" />
          <FieldDescription id="post-body-hint">Markdown shortcuts work too.</FieldDescription>
        </Field>
      </template>,
    )
    const body = new EditorHarness()
    await body.attributeOf('content', 'id').should.equal('post-body')
    await body.read('label').should.equal('Body')
    // A label with no id gets one from the document's. Before Ember 7.1, FieldLabel renders
    // through a classic component, which gives the label an id of its own (ember<N>), so the
    // document takes that one.
    const labelId = (await body.attributeOf('labelElement', 'id')) ?? ''
    if (!/^ember\d+$/.test(labelId)) await the(labelId).should.equal('post-body-label')
    await body.attributeOf('content', 'aria-labelledby').should.equal(labelId)
    await body.read('description').should.equal('Markdown shortcuts work too.')

    await body.locate('labelElement').click()
    await body.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('the placeholder shows while the document is empty, and @invalid and @required are announced', async function () {
    const state = new State()
    state.invalid = true
    await render(
      <template>
        <RichTextEditor
          @label="Comment"
          @placeholder="Leave a comment"
          @invalid={{state.invalid}}
          @required={{true}}
        />
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.read('placeholder').should.equal('Leave a comment')
    await body.read('isEmpty').should.be.true()
    await body.styleOf('content', 'content', '::before').should.equal('"Leave a comment"')
    await body.attributeOf('content', 'aria-required').should.equal('true')
    await body.read('isInvalid').should.be.true()
    const destructive = await body.styleOf('element', 'border-top-color')
    state.invalid = false
    await rerender()
    // invalid, the border is --destructive
    await body.styleOf('element', 'border-top-color').should.not.equal(destructive)

    await body.typeText('Hi')
    await body.read('isEmpty').should.be.false()
    await body.styleOf('content', 'content', '::before').should.equal('none')
    await a11yAudit()
  })

  test('every string is an argument', async function () {
    const labels = {
      toolbar: 'Mise en forme',
      blockType: 'Style',
      paragraph: 'Paragraphe',
      heading: (level: number) => `Titre ${level}`,
      bold: 'Gras',
      undo: 'Annuler',
    }
    await render(<template><RichTextEditor @label="Texte" @labels={{labels}} /></template>)
    const body = new RichTextEditorHarness()
    await body.read('toolbarLabel').should.equal('Mise en forme')
    await body.read('toolLabel', 'bold').should.equal('Gras')
    // the rest keep their English
    await body.read('toolLabel', 'italic').should.equal('Italic')
    await body.read('toolLabel', 'undo').should.equal('Annuler')
    await body.read('blockType').should.equal('Paragraphe')
    await body.read('toolLabel', 'block-type').should.equal('Style: Paragraphe')
    await body.read('blockTypes').should.eql(['Paragraphe', 'Titre 1', 'Titre 2', 'Titre 3'])
    await a11yAudit()
  })

  test('right to left, the arrow keys flip and the document runs from the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl">
            <RichTextEditor @label="المحتوى" @placeholder="اكتب شيئًا" style="width: 640px" />
          </div>
        </DirectionProvider>
      </template>,
    )
    const body = new RichTextEditorHarness()
    await body.styleOf('content', 'direction').should.equal('rtl')
    const bold = await body.boxOf(body.tool('bold'))
    const italic = await body.boxOf(body.tool('italic'))
    // the controls run right to left
    await the(italic.right).should.not.be.above(bold.left)

    await body.focusTool('bold')
    await body.pressKey('ArrowLeft')
    // the left arrow moves forward
    await body.read('focusedTool').should.equal('italic')
    await body.pressKey('ArrowRight')
    await body.read('focusedTool').should.equal('bold')

    await body.styleOf('content', 'content', '::before').should.equal('"اكتب شيئًا"')
    await a11yAudit()
  })

  test('@extensions and @starterKit configure Tiptap, and @onCreate hands over the editor', async function () {
    let created: Editor | undefined
    const onCreate = (editor: Editor) => (created = editor)
    const starterKit = { heading: { levels: [2] as (1 | 2 | 3 | 4 | 5 | 6)[] } }
    await render(
      <template>
        <RichTextEditor
          @label="Body"
          @starterKit={{starterKit}}
          @headingLevels={{array 2}}
          @onCreate={{onCreate}}
        />
      </template>,
    )
    const body = new RichTextEditorHarness()
    // the harness reaches the same editor
    await the(created).should.equal(body.editor)
    await body.setContent('<h1>One</h1>')
    // StarterKit was told to take level 2 only
    await body.read('html').should.equal('<p>One</p>')
    await a11yAudit()
  })

  test('the harness reads the document as HTML, JSON and text', async function () {
    await render(
      <template>
        <RichTextEditor @name="post" @label="Post" @defaultValue="<h2>Hi</h2><p>there</p>" />
      </template>,
    )
    const post = new RichTextEditorHarness('post')
    await post.read('html').should.equal('<h2>Hi</h2><p>there</p>')
    await post.read('text').should.equal('Hi\n\nthere')
    const json: JSONContent = post.json
    await the(json.content?.[0]?.type).should.equal('heading')
    await post.read('isFocused').should.be.false()
    await post.focus()
    await post.read('isFocused').should.be.true()
    await post.blur()
    await post.read('isFocused').should.be.false()
    await post.read('label').should.equal('Post')
    await settled()
    await a11yAudit()
  })

  test('toPlainText reads HTML and JSON alike', async function () {
    await the(toPlainText('<h2>Hi</h2><p>there <strong>you</strong></p>')).should.equal(
      'Hi there you',
    )
    await the(toPlainText('')).should.equal('')
    await the(toPlainText(null)).should.equal('')
    await the(
      toPlainText({
        type: 'doc',
        content: [
          { type: 'paragraph', content: [{ type: 'text', text: 'a' }] },
          { type: 'paragraph', content: [{ type: 'text', text: 'b' }] },
        ],
      }),
    ).should.equal('a b')
    await render(<template><RichTextEditor @label="Body" /></template>)
    await a11yAudit()
  })

  test('the classes and attributes the toolbar renders hold with a hash of labels', async function () {
    await render(
      <template><RichTextEditor @label="Body" @labels={{hash toolbar="Tools"}} /></template>,
    )
    await new RichTextEditorHarness().read('toolbarLabel').should.equal('Tools')
    await a11yAudit()
  })
})
