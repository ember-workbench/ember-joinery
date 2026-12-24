import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import { RovingFocus } from '@ember-joinery/primitives/roving-focus'
import type { Direction } from '@ember-joinery/primitives/direction'
import {
  staticPart,
  staticPartModifier,
  type StaticPartSignature,
} from '../-private/static-part.gts'
import type { PartModifier } from '@ember-joinery/primitives/part'
import type { ComponentLike, WithBoundArgs } from '@glint/template'

/** Which way a toolbar runs, and so which arrow keys move along it. */
export type ToolbarOrientation = 'horizontal' | 'vertical'

/** How tall a toolbar's row is: `sm` 2rem, `default` 2.5rem, `lg` 3rem. */
export type ToolbarSize = 'sm' | 'default' | 'lg'

const GROUP = { class: 'jn-toolbar-group', slot: 'toolbar-group', part: 'group' } as const
const SPACER = { class: 'jn-toolbar-spacer', slot: 'toolbar-spacer', part: 'spacer' } as const
const LEADING = { class: 'jn-toolbar-leading', slot: 'toolbar-leading', part: 'leading' } as const
const CENTER = { class: 'jn-toolbar-center', slot: 'toolbar-center', part: 'center' } as const
const TRAILING = {
  class: 'jn-toolbar-trailing',
  slot: 'toolbar-trailing',
  part: 'trailing',
} as const

export interface ToolbarGroupSignature {
  Blocks: { default: [] }
  Element: HTMLDivElement
}

const Group: TOC<ToolbarGroupSignature> = <template>
  <div
    role="group"
    class={{GROUP.class}}
    data-slot={{GROUP.slot}}
    data-test-jn-part={{GROUP.part}}
    ...attributes
  >{{yield}}</div>
</template>

export interface ToolbarSeparatorSignature {
  Args: {
    /** @internal Bound by the toolbar: the way the toolbar runs. */
    orientation: ToolbarOrientation
  }
  Element: HTMLDivElement
}

/** The line goes across the toolbar: vertical in a row. Horizontal is the role's default. */
const Separator: TOC<ToolbarSeparatorSignature> = <template>
  <div
    role="separator"
    aria-orientation={{if (isHorizontal @orientation) "vertical"}}
    class="jn-toolbar-separator"
    data-slot="toolbar-separator"
    data-test-jn-part="separator"
    ...attributes
  ></div>
</template>

const isHorizontal = (orientation: ToolbarOrientation): boolean => orientation === 'horizontal'

const Spacer = staticPart(SPACER)
const Leading = staticPart(LEADING)
const Center = staticPart(CENTER)
const Trailing = staticPart(TRAILING)
const leading = staticPartModifier(LEADING)
const center = staticPartModifier(CENTER)
const trailing = staticPartModifier(TRAILING)

/** What a toolbar yields: the modifier for its controls, and its parts. */
export interface ToolbarParts {
  /**
   * Put it on each control (`<Button {{t.item}}>`): the controls then share one tab stop, and
   * the arrow keys move between them. `focusable=false` for a disabled one.
   */
  item: RovingFocus['item']
  /** Controls that belong together: a `role="group"`. Name it with `aria-label`. */
  Group: typeof Group
  /** A line between groups: a `role="separator"`, across the way the toolbar runs. */
  Separator: WithBoundArgs<typeof Separator, 'orientation'>
  /** Empty room that pushes what follows to the end. */
  Spacer: ComponentLike<StaticPartSignature>
  /** The start third: a back button, a sidebar toggle, the title. */
  Leading: ComponentLike<StaticPartSignature>
  /** The middle third: the window's main controls, centred. */
  Center: ComponentLike<StaticPartSignature>
  /** The end third: search, an inspector toggle, More. */
  Trailing: ComponentLike<StaticPartSignature>
  /** Makes your own element the leading third. */
  leading: PartModifier<HTMLElement>
  /** Makes your own element the centre third. */
  center: PartModifier<HTMLElement>
  /** Makes your own element the trailing third. */
  trailing: PartModifier<HTMLElement>
}

export interface ToolbarSignature {
  Args: {
    /** Default `horizontal`: the left and right arrows move focus. `vertical`: up and down. */
    orientation?: ToolbarOrientation
    /** Default `default`: a 2.5rem row. */
    size?: ToolbarSize
    /** Whether the arrows wrap round from the last control to the first. Default `true`. */
    loop?: boolean
    /** The text direction, when the document's shouldn't decide. */
    dir?: Direction
    /** Its name, for `ToolbarHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [ToolbarParts] }
  Element: HTMLDivElement
}

/**
 * A row of controls with one tab stop: the WAI-ARIA toolbar. Joinery's own (shadcn/ui has
 * none). Put `{{t.item}}` on each control: Tab enters the toolbar on the control last focused,
 * the arrow keys move between them (left and right swap right to left), and Home and End go to
 * the first and the last. Name it with `aria-label`.
 *
 *   <Toolbar aria-label="Text formatting" as |t|>
 *     <t.Group aria-label="Style">
 *       <Button @variant="ghost" @size="icon" aria-label="Bold" {{t.item}}>…</Button>
 *     </t.Group>
 *     <t.Separator />
 *     <t.Spacer />
 *     <Button {{t.item}}>Share</Button>
 *   </Toolbar>
 *
 * `Leading`, `Center` and `Trailing` lay it out in thirds, as a window's toolbar is.
 */
export default class Toolbar extends Component<ToolbarSignature> {
  roving = new RovingFocus({
    orientation: () => this.orientation,
    loop: () => this.args.loop ?? true,
    dir: () => this.args.dir,
  })

  get orientation(): ToolbarOrientation {
    return this.args.orientation ?? 'horizontal'
  }

  <template>
    <div
      role="toolbar"
      aria-orientation={{this.orientation}}
      dir={{@dir}}
      class="jn-toolbar"
      data-slot="toolbar"
      data-size={{if @size @size "default"}}
      data-test-jn="toolbar"
      data-test-jn-name={{@name}}
      ...attributes
      {{this.roving.group}}
    >{{yield
        (hash
          item=this.roving.item
          Group=Group
          Separator=(component Separator orientation=this.orientation)
          Spacer=Spacer
          Leading=Leading
          Center=Center
          Trailing=Trailing
          leading=leading
          center=center
          trailing=trailing
        )
      }}</div>
  </template>
}
