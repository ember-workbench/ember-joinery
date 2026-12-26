import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn, hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { Ellipsis } from 'lucide'
import { isUndefined } from '@sindresorhus/is'
import { provided } from '@ember-joinery/primitives/dom-context'
import { idFor } from '@ember-joinery/primitives/id'
import { dismissable } from '@ember-joinery/primitives/dismiss'
import { focusScope } from '@ember-joinery/primitives/focus-scope'
import { Presence } from '@ember-joinery/primitives/presence'
import { ShellHost, later, railTabs, shellContextMenu } from '@ember-joinery/primitives/shell'
import Button, { type ButtonVariant } from './button.gts'
import ButtonGroup from './button-group.gts'
import Icon, { type IconNode } from './icon.gts'
import Tabs, { type TabsYield } from './tabs.gts'

const flag = (on: boolean | undefined): '' | undefined => (on ? '' : undefined)
const notFalse = (value: boolean | undefined): '' | undefined => (value === false ? undefined : '')
/** A lone button is glass. A button of a group is not: its group is. */
const materialOf = (variant: ButtonVariant | undefined) => (variant ? undefined : 'jn-material')

export interface RailButtonSignature {
  Args: {
    /** Its name. The rail shows the icon only, so this is its accessible name there. */
    label: string
    /** Its icon: one from `lucide`. */
    icon?: IconNode
    /**
     * Starts the bottom part of the rail: this control and those after it go to the end. Default
     * `false` for a `RailButton`. A `RailAction` is at the end by default (`true`): give `false`
     * to keep it in its place in the order, such as directly under the app's own controls.
     */
    push?: boolean
    /** What makes it the same control in two rail sets, so it stays in place. Default: its label. */
    key?: string
    /** @internal Set by `RailGroup`: the Button variant of a command in a group. */
    variant?: ButtonVariant
    /** Its name, for `RailButtonHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /** More content after the label, such as a badge. */
    default: []
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

/**
 * A command of the rail. In the system strip and on the content it is a round glass button,
 * 48px, with its icon. On a desktop it is a standard Button with its icon and its name:
 *
 *   <RailButton @icon={{Search}} @label="Search" {{on "click" this.search}} />
 *
 * It is Joinery's `Button`. Put it in `<ShellToolbarItems>`, in a shell's `Toolbar` block, or in
 * the `rail` block of a surface.
 */
export const RailButton: TOC<RailButtonSignature> = <template>
  <Button
    @variant={{if @variant @variant "outline"}}
    type="button"
    class={{materialOf @variant}}
    data-material="glass"
    data-jn-rail-button
    data-rail-push={{flag @push}}
    data-rail-key={{@key}}
    data-test-jn="rail-button"
    data-test-jn-name={{@name}}
    ...attributes
  >
    {{#if @icon}}<Icon @icon={{@icon}} />{{/if}}
    <span data-jn-rail-label>{{@label}}</span>
    {{yield}}
  </Button>
</template>

/**
 * The main action of the rail: larger (56px), in the accent, at the end of the rail, or in its
 * place in the order with `@push={{false}}`. It takes
 * the arguments of `RailButton`. A surface that it opens grows from it in its colour:
 *
 *   <RailAction @icon={{Camera}} @label="New at a cafe" {{on "click" this.openCamera}} />
 */
export const RailAction: TOC<RailButtonSignature> = <template>
  <Button
    type="button"
    data-jn-rail-action
    data-rail-push={{notFalse @push}}
    data-rail-key={{@key}}
    data-test-jn="rail-action"
    data-test-jn-name={{@name}}
    ...attributes
  >
    {{#if @icon}}<Icon @icon={{@icon}} />{{/if}}
    <span data-jn-rail-label>{{@label}}</span>
    {{yield}}
  </Button>
</template>

interface GroupCommand {
  label: string
  button: HTMLElement
}

export interface RailMenuItemSignature {
  Args: {
    /** Called when the row is picked, after the menu closes. */
    onSelect?: () => void
    /** `destructive` for a row that deletes. Default `default`. */
    variant?: 'default' | 'destructive'
    /** Whether the row cannot be picked. */
    disabled?: boolean
    /** @internal Bound by the menu: closes it, then runs the row. */
    pick: (onSelect: (() => void) | undefined, event: Event) => void
  }
  Blocks: { default: [] }
  Element: HTMLButtonElement
}

/** A row of a rail context menu, yielded as `menu.Item`. */
const RailMenuItem: TOC<RailMenuItemSignature> = <template>
  <button
    type="button"
    role="menuitem"
    disabled={{@disabled}}
    data-jn-rail-menu-item
    data-variant={{@variant}}
    ...attributes
    {{on "click" (fn @pick @onSelect)}}
  >{{yield}}</button>
</template>

/** A line between the rows of a rail context menu, yielded as `menu.Separator`. */
const RailMenuSeparator: TOC<{ Element: HTMLHRElement }> = <template>
  <hr data-jn-rail-menu-separator ...attributes />
</template>

/** What a rail context menu yields: its rows. */
export interface RailMenuBlockParams {
  /** A row: `<menu.Item @onSelect={{this.pin}}>Pin</menu.Item>`. `@variant="destructive"` for one that deletes. */
  Item: WithBoundArgs<typeof RailMenuItem, 'pick'>
  /** A line between rows. */
  Separator: typeof RailMenuSeparator
}

export interface RailContextMenuSignature {
  Args: {
    /** The name of its button, and of the menu. */
    label: string
    /** The icon of its button. Default lucide's `ellipsis`. */
    icon?: IconNode
    /** @internal Set by `RailGroup`: the id the machine knows the group by. */
    group: string
  }
  Blocks: {
    /** The rows of the menu, after the group's other commands: `<menu.Item>`, `<menu.Separator>`. */
    default: [RailMenuBlockParams]
  }
}

const MOVES: Record<string, (at: number, count: number) => number> = {
  ArrowDown: (at, count) => (at + 1) % count,
  // With no row in focus (-1), it goes to the last row.
  ArrowUp: (at, count) => (Math.max(at, 0) - 1 + count) % count,
  Home: () => 0,
  End: (_, count) => count - 1,
}

/** How long a command of the group waits after its row is picked: the menu closes first. */
const RUN_AFTER = 220

/**
 * The context menu of a rail group, yielded as `group.Menu`: the last button of the group, and
 * a menu that takes the place of the group. The menu is in the document of the shell, over the
 * content and the rail: it starts as the group and grows on the spring into its own shape, from
 * the top and the outer edge of the group. It lists the group's other commands first, then its
 * own rows. A row of the group runs that command.
 *
 * The shell's machine knows it (`openContextMenu(groupId)`, `pick(itemId)`, `close()`), so
 * Escape closes it before the surface under it. A press outside it closes it and does no more.
 * The arrow keys, Home and End move in it. Focus goes back to its button when it closes.
 */
export class RailContextMenu extends Component<RailContextMenuSignature> {
  readonly marker = isUndefined(globalThis.document) ? undefined : document.createTextNode('')
  /** Open, for a group in no shell. */
  @tracked local = false
  @tracked others: GroupCommand[] = []

  get host(): ShellHost | undefined {
    return this.marker && provided(this.marker, ShellHost)
  }

  get isOpen(): boolean {
    const machine = this.host?.machine
    return machine ? machine.contextGroup === this.args.group : this.local
  }

  get menuId(): string {
    return idFor(this, 'menu')
  }

  get group(): HTMLElement | undefined {
    return this.marker?.parentElement?.closest<HTMLElement>('[data-jn-rail-group]') ?? undefined
  }

  /** Where the menu renders: over the stacks of the shell, or the page when there is no shell. */
  get target(): HTMLElement | undefined {
    return this.host?.shell?.overlay ?? this.marker?.ownerDocument.body
  }

  setOpen = (open: boolean): void => {
    const machine = this.host?.machine
    if (open) {
      const buttons = this.group?.querySelectorAll<HTMLElement>(
        'button:not([data-jn-rail-menu-trigger])',
      )
      this.others = Array.from(buttons ?? [], button => ({
        label: (button.getAttribute('aria-label') ?? button.textContent ?? '').trim(),
        button,
      }))
    }
    if (!machine) this.local = open
    else if (open) machine.openContextMenu(this.args.group)
    else if (machine.contextGroup === this.args.group) machine.close()
  }

  toggle = (): void => this.setOpen(!this.isOpen)

  close = (): void => this.setOpen(false)

  /** A row was picked: the menu closes through the machine, then the row runs. */
  pick = (onSelect: (() => void) | undefined, event: Event): void => {
    const machine = this.host?.machine
    const row = event.currentTarget as HTMLElement
    if (machine?.contextGroup === this.args.group) machine.pick((row.textContent ?? '').trim())
    else this.local = false
    onSelect?.()
  }

  /** A row of the group: the menu closes, and then the command runs from its own button. */
  run = (command: GroupCommand): void => later(RUN_AFTER, () => command.button.click())

  keys = (event: KeyboardEvent): void => {
    const move = MOVES[event.key]
    const menu = event.currentTarget as HTMLElement
    const rows = Array.from(menu.querySelectorAll<HTMLElement>('[role="menuitem"]:not(:disabled)'))
    if (!move || rows.length === 0) return
    event.preventDefault()
    const at = rows.indexOf(menu.ownerDocument.activeElement as HTMLElement)
    rows[move(at, rows.length)]?.focus()
  }

  <template>
    {{this.marker}}
    <Button
      @variant="ghost"
      type="button"
      aria-haspopup="menu"
      aria-expanded={{if this.isOpen "true" "false"}}
      aria-controls={{if this.isOpen this.menuId}}
      data-jn-rail-button
      data-jn-rail-menu-trigger
      {{on "click" this.toggle}}
    >
      <Icon @icon={{if @icon @icon Ellipsis}} />
      <span data-jn-rail-label>{{@label}}</span>
    </Button>
    {{#if this.target}}
      <Presence @present={{this.isOpen}} as |presence|>
        {{#in-element this.target insertBefore=null}}
          <div
            id={{this.menuId}}
            role="menu"
            aria-label={{@label}}
            tabindex="-1"
            data-jn-rail-menu
            data-state={{if this.isOpen "open" "closed"}}
            data-test-jn="rail-menu"
            {{presence.ref}}
            {{shellContextMenu this.host this.group this.isOpen}}
            {{focusScope trapped=true loop=true}}
            {{dismissable onDismiss=this.close}}
            {{on "keydown" this.keys}}
          >
            <div data-jn-rail-menu-glass></div>
            <div data-jn-rail-menu-rows>
              {{#each this.others as |command|}}
                <RailMenuItem
                  @pick={{this.pick}}
                  @onSelect={{fn this.run command}}
                  data-from-group
                >{{command.label}}</RailMenuItem>
              {{/each}}
              {{#if this.others.length}}<RailMenuSeparator />{{/if}}
              {{yield
                (hash Item=(component RailMenuItem pick=this.pick) Separator=RailMenuSeparator)
              }}
            </div>
          </div>
        {{/in-element}}
      </Presence>
    {{/if}}
  </template>
}

export interface RailGroupSignature {
  Args: {
    /** Its name for assistive technology. */
    label: string
    /** The id the shell's machine knows its context menu by. Default: an id of its own. */
    id?: string
    /** Starts the bottom part of the rail. */
    push?: boolean
    /** Its name, for `RailGroupHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    default: [
      {
        /** A command of the group: a `RailButton`. */
        Button: WithBoundArgs<typeof RailButton, 'variant'>
        /** The context menu of the group: its last button. */
        Menu: WithBoundArgs<typeof RailContextMenu, 'group'>
      },
    ]
  }
  Element: HTMLElement
}

/**
 * Commands that belong together, as one glass pill in the rail and a `ButtonGroup` on a
 * desktop:
 *
 *   <RailGroup @label="Post" as |group|>
 *     <group.Button @icon={{Plus}} @label="New post" {{on "click" this.newPost}} />
 *     <group.Button @icon={{Eye}} @label="Preview" {{on "click" this.preview}} />
 *     <group.Menu @label="More" as |menu|>
 *       <menu.Item @onSelect={{this.pin}}>Pin</menu.Item>
 *     </group.Menu>
 *   </RailGroup>
 */
export class RailGroup extends Component<RailGroupSignature> {
  get id(): string {
    return this.args.id ?? idFor(this)
  }

  <template>
    <ButtonGroup
      @name={{@name}}
      class="jn-material"
      data-material="glass"
      aria-label={{@label}}
      data-jn-rail-group
      data-rail-push={{flag @push}}
      data-test-jn="rail-group"
      ...attributes
    >
      {{yield
        (hash
          Button=(component RailButton variant="ghost")
          Menu=(component RailContextMenu group=this.id)
        )
      }}
    </ButtonGroup>
  </template>
}

interface RailTabSignature {
  Args: {
    /** The value of the tab. */
    value: string
    /** Its name. The rail shows the icon only. */
    label: string
    /** Its icon: one from `lucide`. */
    icon?: IconNode
    /**
     * Whether the user cannot choose it now. It is dim and has `aria-disabled`, and it keeps
     * its place in the tab order. A press does not change the value: the tabs call `@onLocked`.
     */
    locked?: boolean
    /** @internal Bound by `RailTabs`. */
    Trigger: TabsYield['Trigger']
    /** @internal Bound by `RailTabs`: its `@onLocked`. */
    onLocked?: (value: string) => void
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

/** A press on a tab: the app hears of it when the tab is locked. The script stops the choice. */
const refused = (
  locked: boolean | undefined,
  onLocked: ((value: string) => void) | undefined,
  value: string,
): void => {
  if (locked) onLocked?.(value)
}

const RailTab: TOC<RailTabSignature> = <template>
  <@Trigger
    @value={{@value}}
    data-jn-rail-tab
    aria-disabled={{if @locked "true"}}
    data-locked={{flag @locked}}
    ...attributes
    {{on "click" (fn refused @locked @onLocked @value)}}
  >
    {{#if @icon}}<Icon @icon={{@icon}} />{{/if}}
    <span data-jn-rail-label>{{@label}}</span>
  </@Trigger>
</template>

export interface RailTabsSignature {
  Args: {
    /** The name of the tab list for assistive technology. */
    label: string
    /** The value of the chosen tab. */
    value?: string
    /** Called with the value of the tab that the user chose. */
    onValueChange?: (value: string, previous: string) => void
    /**
     * Called with the value of a locked tab (`@locked` on the tab) that the user pressed. The
     * value does not change. Tell the user why the tab is locked.
     */
    onLocked?: (value: string) => void
    /** Whether it starts the bottom part of the rail. Default `true`. */
    push?: boolean
    /** Its name, for `RailTabsHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    default: [
      {
        /** A tab: `<tabs.Tab @value="posts" @icon={{FileText}} @label="Posts" />`. */
        Tab: WithBoundArgs<typeof RailTab, 'Trigger' | 'onLocked'>
      },
    ]
  }
  Element: HTMLDivElement
}

/**
 * The sections of the app, as a glass pill where one is chosen. It is not a command: the chosen
 * one stays marked. It is Joinery's `Tabs` with no panels (a tab list): the app shows the page
 * for `@value`. In the rail and on the content, one mark (a circle) moves to the chosen tab on
 * the bouncy spring. A press on the tab that is already chosen sends the `ShellStack` that
 * shows to its first page.
 *
 *   <RailTabs @label="Sections" @value={{this.tab}} @onValueChange={{this.setTab}} as |tabs|>
 *     <tabs.Tab @value="posts" @icon={{FileText}} @label="Posts" />
 *     <tabs.Tab @value="cafes" @icon={{Store}} @label="Cafes" />
 *   </RailTabs>
 *
 * A tab with `@locked={{true}}` is dim and has `aria-disabled`. A press on it does not change
 * the value: the tabs call `@onLocked` with its value, so the app can tell the user why.
 */
export const RailTabs: TOC<RailTabsSignature> = <template>
  <Tabs
    @value={{@value}}
    @onValueChange={{@onValueChange}}
    @activationMode="manual"
    @name={{@name}}
    data-jn-rail-tabs
    data-rail-push={{notFalse @push}}
    data-test-jn="rail-tabs"
    ...attributes
    {{railTabs}}
    as |tabs|
  >
    <tabs.List class="jn-material" data-material="glass" aria-label={{@label}}>
      {{! One mark for the chosen tab: the style sheet moves it with a transform. }}
      <span data-jn-rail-tabs-mark aria-hidden="true"></span>
      {{yield (hash Tab=(component RailTab Trigger=tabs.Trigger onLocked=@onLocked))}}
    </tabs.List>
  </Tabs>
</template>
