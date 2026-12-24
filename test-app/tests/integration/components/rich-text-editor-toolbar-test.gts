import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { array } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type { Editor } from '@tiptap/core'
import { tab, the } from '@ember-joinery/test-support'
import { RichTextEditor } from '@ember-joinery/tiptap'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const MOD = /Mac|iP(hone|[oa]d)/.test(navigator.platform) ? 'Meta' : 'Control'

/** The toolbar's DOM, without the ids that each render gives out. */
function markup(harness: RichTextEditorHarness): string {
  return harness
    .toolbar!.outerHTML.replace(
      /\s(id|aria-controls|aria-describedby|aria-labelledby|tabindex)="[^"]*"/g,
      '',
    )
    .replace(/<!---->/g, '')
    .replace(/\s+/g, ' ')
    .replace(/> </g, '><')
}

module('Integration | components | rich-text-editor | toolbar parts', function (hooks) {
  setupRenderingTest(hooks)

  test('e.Toolbar takes its tools as parts, in template order, with app buttons between them', async function () {
    const inserted: string[] = []
    const mention = (editor: Editor) => () => {
      inserted.push('mention')
      editor.chain().insertContent('@ada').run()
    }
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <RichTextEditor @name="body" @label="Body" @defaultValue="<p>Hello</p>" as |e|>
          <e.Toolbar as |tb|>
            <tb.Group><tb.Bold /><tb.Italic /></tb.Group>
            <tb.Separator />
            <button type="button" aria-label="Mention" {{on "click" (mention e.editor)}}>@</button>
            <button type="button">Link</button>
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    await body.attributeOf('toolbar', 'role').should.equal('toolbar')
    await body.attributeOf('toolbar', 'aria-label').should.equal('Formatting')
    // the template order
    await body.read('tools').should.eql(['bold', 'italic', 'Mention', 'Link'])
    await body.read('separators').should.equal(1)
    await body.read('toolLabel', 'bold').should.equal('Bold')
    await body.read('toolShortcut', 'italic').should.equal(`${MOD}+I`)
    // one tab stop for the toolbar
    await body.attributeOf(body.tool('Mention'), 'tabindex').should.equal('-1')

    await new FixtureHarness('before').locate().click()
    await tab()
    // Tab enters on the first control
    await body.read('focusedTool').should.equal('bold')
    await body.pressKey('ArrowRight')
    await body.read('focusedTool').should.equal('italic')
    await body.pressKey('ArrowRight')
    // the arrows reach an app button
    await body.read('focusedTool').should.equal('Mention')
    // and the tab stop follows focus to it
    await body.read('tabStop').should.equal('Mention')
    await body.pressKey('ArrowRight')
    await body.read('focusedTool').should.equal('Link')
    await body.pressKey('ArrowRight')
    // and wrap round
    await body.read('focusedTool').should.equal('bold')
    await body.pressKey('End')
    await body.read('focusedTool').should.equal('Link')
    await body.pressKey('Home')
    await body.read('focusedTool').should.equal('bold')

    await body.focusTool('Mention')
    await tab()
    // Tab leaves the toolbar for the document
    await body.read('isFocused').should.be.true()
    await tab({ shift: true })
    // and Shift+Tab comes back to the app button
    await body.read('focusedTool').should.equal('Mention')

    await body.selectAll()
    await body.press('bold')
    await body.read('isActive', 'bold').should.be.true()
    await body.read('html').should.equal('<p><strong>Hello</strong></p>')
    await body.press('Mention')
    // an app button does its own work
    await the(inserted).should.eql(['mention'])
    await a11yAudit()
  })

  test('the default toolbar renders the same parts as the block', async function () {
    const tools = ['block-type', 'bold', 'italic', 'undo', 'redo'] as const
    await render(
      <template>
        <RichTextEditor @name="given" @label="Given" @toolbar={{tools}} />
        <RichTextEditor @name="declared" @label="Declared" as |e|>
          <e.Toolbar as |tb|>
            <tb.BlockType />
            <tb.Separator />
            <tb.Group><tb.Bold /><tb.Italic /></tb.Group>
            <tb.Separator />
            <tb.Group><tb.Undo /><tb.Redo /></tb.Group>
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const given = new RichTextEditorHarness('given')
    const declared = new RichTextEditorHarness('declared')
    await declared.read('tools').should.eql(['block-type', 'bold', 'italic', 'undo', 'redo'])
    await the(markup(declared)).should.equal(markup(given))
    await a11yAudit()
  })

  test('every tool has a part', async function () {
    await render(
      <template>
        <RichTextEditor @name="body" @label="Body" @defaultValue="<p>Hello</p>" as |e|>
          <e.Toolbar as |tb|>
            <tb.BlockType />
            <tb.Bold />
            <tb.Italic />
            <tb.Underline />
            <tb.Strike />
            <tb.Code />
            <tb.BulletList />
            <tb.OrderedList />
            <tb.Blockquote />
            <tb.CodeBlock />
            <tb.Undo />
            <tb.Redo />
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    await body
      .read('tools')
      .should.eql([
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
      ])
    await body.moveCursor('end')
    await body.press('bullet-list')
    await body.read('isActive', 'bullet-list').should.be.true()
    // undo has work now
    await body.read('isToolDisabled', 'undo').should.be.false()
    await a11yAudit()
  })

  test('<e.Toolbar /> without a block shows the tools of @toolbar', async function () {
    await render(
      <template>
        <RichTextEditor @name="body" @label="Body" @toolbar={{array "bold" "undo"}} as |e|>
          <e.Toolbar />
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    await body.read('tools').should.eql(['bold', 'undo'])
    await body.read('separators').should.equal(1)
    await a11yAudit()
  })

  test('an app button that the block adds later joins the arrow keys', async function () {
    class State {
      @tracked extra = false
    }
    const state = new State()
    await render(
      <template>
        <RichTextEditor @name="body" @label="Body" as |e|>
          <e.Toolbar as |tb|>
            <tb.Bold />
            {{#if state.extra}}
              <button type="button">Extra</button>
            {{/if}}
            <tb.Italic />
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    state.extra = true
    await rerender()
    await body.read('tools').should.eql(['bold', 'Extra', 'italic'])
    await body.locate(body.tool('bold')).focus()
    await body.pressKey('ArrowRight')
    await body.read('focusedTool').should.equal('Extra')
    await body.pressKey('ArrowRight')
    await body.read('focusedTool').should.equal('italic')
    await a11yAudit()
  })

  test('the parts follow the editor: disabled, and no toolbar when read-only', async function () {
    class State {
      @tracked disabled = true
      @tracked readonly = false
    }
    const state = new State()
    await render(
      <template>
        <RichTextEditor
          @name="body"
          @label="Body"
          @disabled={{state.disabled}}
          @readonly={{state.readonly}}
          as |e|
        >
          <e.Toolbar as |tb|>
            <tb.Group><tb.Bold /><tb.Undo /></tb.Group>
          </e.Toolbar>
        </RichTextEditor>
      </template>,
    )
    const body = new RichTextEditorHarness('body')
    await body.read('isToolDisabled', 'bold').should.be.true()
    await body.attributeOf(body.tool('bold'), 'disabled').should.not.be.null()
    // Tab skips the toolbar
    await body.attributeOf('toolbar', 'tabindex').should.equal('-1')

    state.disabled = false
    state.readonly = true
    await rerender()
    // a read-only editor shows no toolbar
    await body.read('toolbar').should.equal(null)
    await a11yAudit()
  })
})
