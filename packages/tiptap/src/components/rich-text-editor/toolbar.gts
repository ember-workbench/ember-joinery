import Component from '@glimmer/component'
import { get, hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import type { ChainedCommands, Editor } from '@tiptap/core'
import { modifier } from 'ember-modifier'
import { ChevronDown } from 'lucide'
import {
  Button,
  DropdownMenu,
  Icon,
  Kbd,
  KbdGroup,
  Separator,
  Tooltip,
  toggleGroupItemAttributes,
  toggleGroupItemClasses,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import { RovingFocus } from '@ember-joinery/primitives/roving-focus'
import {
  GROUPS,
  TOOLS,
  ariaShortcut,
  blockTypeShortcut,
  currentBlockType,
  setBlockType,
  shortcutKeys,
  type BlockType,
  type HeadingLevel,
  type RichTextLabels,
  type RichTextTool,
  type ToolSpec,
} from './tools.ts'
import { translate } from '@ember-joinery/primitives/i18n'
import { messages } from '../../messages.ts'

/** A tool that is a button: a toggle for a mark or a block, or a history button. */
type ButtonTool = Exclude<RichTextTool, 'block-type'>

/** A group of the default toolbar: the text style menu, or the buttons of one group. */
type DefaultGroup = { tools: ButtonTool[] } | { tools: null }

interface BlockTypeOption {
  value: BlockType
  label: string
  keys: string
}

/** The look of a toggle: a small Toggle Group item, one step from its neighbours. */
const TOGGLE_STYLE = { size: 'sm', spacing: 1 } as const
const TOGGLE_CLASSES = toggleGroupItemClasses(TOGGLE_STYLE)
const TOGGLE_ATTRIBUTES = toggleGroupItemAttributes(TOGGLE_STYLE)

const not = (value: unknown): boolean => !value

/**
 * Keeps a toggle's own `data-state` (`on`, `off`) on it while its tooltip opens and closes:
 * the tooltip's trigger sets its own `data-state` on the same element, and the toggle's
 * pressed look, and Radix's toggle contract, read this one. It reads the tooltip's state, so
 * it runs after the trigger's part each time that changes, and wins. The part is the
 * tooltip's (`trigger`), whose root is around it.
 */
const pinToggle = part<HTMLElement, { pressed: boolean; tooltip: string }>(named => {
  void named.tooltip
  return {
    attributes: {
      'data-state': named.pressed ? 'on' : 'off',
      'data-test-jn-part': 'trigger',
    },
  }
})

interface ToolSignature {
  Args: {
    /** @internal The toolbar. */
    toolbar: RichTextToolbar
    /** @internal The tool. */
    name: ButtonTool
  }
  /** The toggle's `button`, or the history Button's. */
  Element: HTMLButtonElement | HTMLAnchorElement
}

/**
 * One tool as a button, `tb.Bold` to `tb.Redo`: a toggle for a mark or a block (`aria-pressed`,
 * a small Toggle Group item), or a ghost icon Button for undo and redo. Each has a Tooltip with
 * its name and its shortcut.
 */
class Tool extends Component<ToolSignature> {
  get spec(): ToolSpec {
    return TOOLS[this.args.name]
  }

  get isToggle(): boolean {
    return !(GROUPS.history as readonly ButtonTool[]).includes(this.args.name)
  }

  get label(): string {
    return this.args.toolbar.args.labels[this.args.name]
  }

  get keys(): string[] {
    return shortcutKeys(this.spec.shortcut, this)
  }

  get ariaKeys(): string {
    return ariaShortcut(this.spec.shortcut)
  }

  /** Whether its mark or block is on at the cursor. */
  isPressed = (_revision: number): boolean => this.spec.isActive(this.args.toolbar.args.editor)

  /** Whether it can run now: undo and redo need something to undo or redo. */
  canRun = (_revision: number): boolean => this.spec.can(this.args.toolbar.args.editor)

  press = (): void => {
    const { toolbar } = this.args
    if (toolbar.args.disabled || !this.spec.can(toolbar.args.editor)) return
    toolbar.args.run(this.spec.run)
  }

  <template>
    <Tooltip @name={{@name}} as |t|>
      {{#if this.isToggle}}
        {{#let (this.isPressed @toolbar.args.revision) as |pressed|}}
          <button
            type="button"
            class={{TOGGLE_CLASSES}}
            data-slot={{get TOGGLE_ATTRIBUTES "data-slot"}}
            data-variant={{get TOGGLE_ATTRIBUTES "data-variant"}}
            data-size={{get TOGGLE_ATTRIBUTES "data-size"}}
            data-spacing={{get TOGGLE_ATTRIBUTES "data-spacing"}}
            aria-pressed={{if pressed "true" "false"}}
            data-disabled={{if @toolbar.args.disabled ""}}
            disabled={{@toolbar.args.disabled}}
            data-test-jn-value={{@name}}
            aria-label={{this.label}}
            aria-keyshortcuts={{this.ariaKeys}}
            ...attributes
            {{t.trigger}}
            {{pinToggle pressed=pressed tooltip=t.state}}
            {{@toolbar.roving.item tabStopId=@name focusable=(not @toolbar.args.disabled)}}
            {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- A press must not take the focus from the text. }}
            {{on "mousedown" @toolbar.keepSelection}}
            {{on "click" this.press}}
          >
            <Icon @icon={{this.spec.icon}} />
          </button>
        {{/let}}
      {{else}}
        <Button
          @variant="ghost"
          @size="icon-sm"
          aria-label={{this.label}}
          aria-keyshortcuts={{this.ariaKeys}}
          aria-disabled={{unless (this.canRun @toolbar.args.revision) "true"}}
          disabled={{@toolbar.args.disabled}}
          data-test-jn-value={{@name}}
          ...attributes
          {{t.trigger}}
          {{@toolbar.roving.item tabStopId=@name focusable=(not @toolbar.args.disabled)}}
          {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- A press must not take the focus from the text. }}
          {{on "mousedown" @toolbar.keepSelection}}
          {{on "click" this.press}}
        >
          <Icon @icon={{this.spec.icon}} />
        </Button>
      {{/if}}
      <t.Content>
        {{this.label}}
        <KbdGroup>
          {{#each this.keys as |key|}}<Kbd>{{key}}</Kbd>{{/each}}
        </KbdGroup>
      </t.Content>
    </Tooltip>
  </template>
}

interface BlockTypeSignature {
  Args: {
    /** @internal The toolbar. */
    toolbar: RichTextToolbar
  }
  /** The menu's trigger, a Button. */
  Element: HTMLButtonElement | HTMLAnchorElement
}

/** The text style menu, `tb.BlockType`: a Dropdown Menu of a paragraph and the headings. */
class BlockTypeTool extends Component<BlockTypeSignature> {
  /** Whether the last close of the menu followed a choice. */
  #chose = false

  get blockTypes(): BlockTypeOption[] {
    const { labels, headingLevels } = this.args.toolbar.args
    const option = (value: BlockType, label: string): BlockTypeOption => ({
      value,
      label,
      keys: shortcutKeys(blockTypeShortcut(value), this).join(''),
    })
    return [
      option('paragraph', labels.paragraph),
      ...headingLevels.map(level => option(`heading-${level}`, labels.heading(level))),
    ]
  }

  /** The text style at the cursor; `''` in a code block, which has none. */
  blockType = (_revision: number): string => currentBlockType(this.args.toolbar.args.editor) ?? ''

  /** What the trigger shows: the style at the cursor, or the menu's name in a code block. */
  blockTypeText = (_revision: number): string => {
    const { editor, labels } = this.args.toolbar.args
    const current = currentBlockType(editor)
    const option = this.blockTypes.find(type => type.value === current)
    return option?.label ?? (current ? this.headingLabel(current) : labels.blockType)
  }

  /** The trigger's name: what it is for, then what it shows, so its text is in its name. */
  blockTypeName = (revision: number): string => {
    const text = this.blockTypeText(revision)
    const name = this.args.toolbar.args.labels.blockType
    return text === name ? name : translate(this, messages.blockTypeName, { name, style: text })
  }

  headingLabel(type: BlockType): string {
    const { labels } = this.args.toolbar.args
    if (type === 'paragraph') return labels.paragraph
    return labels.heading(Number(type.slice('heading-'.length)) as HeadingLevel)
  }

  choose = (value: string): void => {
    this.#chose = true
    this.args.toolbar.args.run(chain => setBlockType(chain, value as BlockType))
  }

  /** After a choice, focus goes back to the document, where the style was applied. */
  afterClose = (event: Event): void => {
    if (!this.#chose) return
    this.#chose = false
    event.preventDefault()
    this.args.toolbar.args.focusDocument()
  }

  <template>
    <DropdownMenu as |m|>
      <Button
        @variant="ghost"
        @size="sm"
        class="jn-rich-text-editor-block-type"
        aria-label={{this.blockTypeName @toolbar.args.revision}}
        disabled={{@toolbar.args.disabled}}
        data-test-jn-value="block-type"
        ...attributes
        {{m.trigger}}
        {{@toolbar.roving.item tabStopId="block-type" focusable=(not @toolbar.args.disabled)}}
      >
        {{this.blockTypeText @toolbar.args.revision}}
        <Icon @icon={{ChevronDown}} data-icon="inline-end" />
      </Button>
      <m.Content @align="start" @onCloseAutoFocus={{this.afterClose}}>
        <m.RadioGroup
          @value={{this.blockType @toolbar.args.revision}}
          @onValueChange={{this.choose}}
          as |g|
        >
          {{#each this.blockTypes as |type|}}
            <g.Item @value={{type.value}}>
              {{type.label}}
              <m.Shortcut>{{type.keys}}</m.Shortcut>
            </g.Item>
          {{/each}}
        </m.RadioGroup>
      </m.Content>
    </DropdownMenu>
  </template>
}

/** `tb.Group`: tools that belong together, such as the marks. */
const ToolbarGroup: TOC<{ Element: HTMLDivElement; Blocks: { default: [] } }> = <template>
  <div
    role="group"
    class="jn-rich-text-editor-group"
    data-slot="rich-text-editor-group"
    data-test-jn-part="group"
    ...attributes
  >{{yield}}</div>
</template>

/** `tb.Separator`: a vertical Separator between two groups. */
const ToolbarSeparator: TOC<{ Element: HTMLElement }> = <template>
  <Separator
    @orientation="vertical"
    class="jn-rich-text-editor-separator"
    data-test-jn-part="separator"
    ...attributes
  />
</template>

/** The tools of `@toolbar` in their groups, with a Separator between two groups. */
const DefaultTools: TOC<{ Args: { toolbar: RichTextToolbar } }> = <template>
  {{#each @toolbar.groups as |group index|}}
    {{#if index}}
      <ToolbarSeparator />
    {{/if}}
    {{#if group.tools}}
      <ToolbarGroup>
        {{#each group.tools as |name|}}
          <Tool @toolbar={{@toolbar}} @name={{name}} />
        {{/each}}
      </ToolbarGroup>
    {{else}}
      <BlockTypeTool @toolbar={{@toolbar}} />
    {{/if}}
  {{/each}}
</template>

/** One tool, bound to its toolbar. */
export type RichTextToolPart = WithBoundArgs<typeof Tool, 'toolbar' | 'name'>

/** What `<e.Toolbar as |tb|>` yields: one part for each tool, and `Group` and `Separator`. */
export interface RichTextToolbarParts {
  /** The text style menu. */
  BlockType: WithBoundArgs<typeof BlockTypeTool, 'toolbar'>
  Bold: RichTextToolPart
  Italic: RichTextToolPart
  Underline: RichTextToolPart
  Strike: RichTextToolPart
  Code: RichTextToolPart
  BulletList: RichTextToolPart
  OrderedList: RichTextToolPart
  Blockquote: RichTextToolPart
  CodeBlock: RichTextToolPart
  Undo: RichTextToolPart
  Redo: RichTextToolPart
  /** Tools that belong together: `<tb.Group><tb.Bold /><tb.Italic /></tb.Group>`. */
  Group: typeof ToolbarGroup
  /** A vertical Separator between two groups. */
  Separator: typeof ToolbarSeparator
}

export interface RichTextToolbarSignature {
  Args: {
    editor: Editor
    /** Bumped on every transaction, so what the toolbar reads from the editor re-renders. */
    revision: number
    /** The tools of the default toolbar (`@toolbar`), when there is no block. */
    tools: ReadonlySet<RichTextTool>
    headingLevels: readonly HeadingLevel[]
    labels: RichTextLabels
    /** The document's id, which the toolbar controls (`aria-controls`). */
    contentId: string
    /** Whether every control is disabled (the editor is). */
    disabled: boolean
    /** Whether the editor is read-only: it shows no toolbar. */
    readonly: boolean
    /** Runs a command; focus stays in the toolbar when it is there. */
    run: (command: (chain: ChainedCommands) => ChainedCommands) => void
    /** Sends focus back to the document. */
    focusDocument: () => void
  }
  Blocks: {
    /** The tools, as parts, in the order the toolbar shows them. */
    default: [RichTextToolbarParts]
  }
  Element: HTMLDivElement
}

/**
 * The editor's toolbar, WAI-ARIA's toolbar pattern: one tab stop, the arrow keys (flipped right
 * to left), Home and End moving between its controls. The text style is a Dropdown Menu, marks
 * and blocks are toggles, and undo and redo are Buttons, each with a Tooltip naming it and its
 * shortcut. With a block, the block gives the tools as parts; an app's own button in the
 * toolbar joins the arrow keys. Without one, it shows the tools of `@toolbar` in their groups,
 * with Separators between the groups, through the same parts.
 */
export default class RichTextToolbar extends Component<RichTextToolbarSignature> {
  roving = new RovingFocus({ orientation: () => 'horizontal', loop: () => true })

  /** The groups of the default toolbar: the text style menu, then the marks, blocks, history. */
  get groups(): DefaultGroup[] {
    const { tools } = this.args
    const shown = (names: readonly RichTextTool[]): ButtonTool[] =>
      names.filter((name): name is ButtonTool => name !== 'block-type' && tools.has(name))
    const groups: DefaultGroup[] = []
    if (tools.has('block-type')) groups.push({ tools: null })
    for (const names of [GROUPS.marks, GROUPS.blocks, GROUPS.history]) {
      const buttons = shown(names)
      if (buttons.length) groups.push({ tools: buttons })
    }
    return groups
  }

  /** Whether it shows: a block shows unless the editor is read-only; else, any tool. */
  shows = (hasBlock: boolean): boolean =>
    hasBlock ? !this.args.readonly : this.args.tools.size > 0

  /** A press on a control keeps the document's selection: focus stays where it was. */
  keepSelection = (event: MouseEvent): void => event.preventDefault()

  /**
   * Each button in the toolbar that is not a tool, such as an app's own, joins the tab stop and
   * the arrow keys. It runs after the tools' own modifiers, and again when the block adds a
   * button later.
   */
  adoptButtons = modifier((toolbar: HTMLElement) => {
    const adopted = new Map<HTMLElement, () => void>()
    const scan = () => {
      for (const [element, release] of adopted) {
        if (!toolbar.contains(element)) {
          release()
          adopted.delete(element)
        }
      }
      for (const button of toolbar.querySelectorAll('button')) {
        if (!adopted.has(button) && !this.roving.isItem(button)) {
          adopted.set(button, this.roving.adopt(button))
        }
      }
    }
    const observer = new MutationObserver(scan)
    observer.observe(toolbar, { childList: true, subtree: true })
    queueMicrotask(scan)
    return () => {
      observer.disconnect()
      for (const release of adopted.values()) release()
    }
  })

  <template>
    {{#if (this.shows (has-block))}}
      <div
        role="toolbar"
        aria-label={{@labels.toolbar}}
        aria-controls={{@contentId}}
        aria-orientation="horizontal"
        class="jn-rich-text-editor-toolbar jn-input-group-addon jn-input-group-addon-align-block-start border-b"
        data-slot="rich-text-editor-toolbar"
        data-align="block-start"
        data-test-jn-part="toolbar"
        ...attributes
        {{this.roving.group}}
        {{this.adoptButtons}}
      >
        {{#if (has-block)}}
          {{yield
            (hash
              BlockType=(component BlockTypeTool toolbar=this)
              Bold=(component Tool toolbar=this name="bold")
              Italic=(component Tool toolbar=this name="italic")
              Underline=(component Tool toolbar=this name="underline")
              Strike=(component Tool toolbar=this name="strike")
              Code=(component Tool toolbar=this name="code")
              BulletList=(component Tool toolbar=this name="bullet-list")
              OrderedList=(component Tool toolbar=this name="ordered-list")
              Blockquote=(component Tool toolbar=this name="blockquote")
              CodeBlock=(component Tool toolbar=this name="code-block")
              Undo=(component Tool toolbar=this name="undo")
              Redo=(component Tool toolbar=this name="redo")
              Group=ToolbarGroup
              Separator=ToolbarSeparator
            )
          }}
        {{else}}
          <DefaultTools @toolbar={{this}} />
        {{/if}}
      </div>
    {{/if}}
  </template>
}
