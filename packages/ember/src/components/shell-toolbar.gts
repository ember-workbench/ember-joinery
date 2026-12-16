import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ChevronLeft } from 'lucide'
import { Consume, provided } from '@ember-joinery/primitives/dom-context'
import { t } from '@ember-joinery/primitives/i18n'
import { isUndefined } from '@sindresorhus/is'
import {
  ShellHost,
  railSets,
  shellReadout,
  type ShellChrome,
} from '@ember-joinery/primitives/shell'
import { messages } from '../messages.ts'
import { RailButton } from './shell-rail.gts'

export type {
  ShellChrome,
  ShellRailBackdrop,
  ShellToolbarMode,
} from '@ember-joinery/primitives/shell'

/**
 * The shell of one root (`AppShell`, `WindowFrame`, `SplitView`, `Inspector`): `ShellHost` of
 * `@ember-joinery/primitives/shell`. The root makes one, renders `marker` before the
 * `<Provide>` of it, and renders `<ShellToolbarRail>` as its last child.
 */
export { ShellHost as ShellToolbarHost }

/** Whether there is a DOM: a server-side render has no `document`, and so no rail. */
const hasDocument = () => !isUndefined(globalThis.document)

const materialOf = (chrome: ShellChrome) => (chrome === 'docked' ? 'jn-material' : undefined)
/** In the strip and on the content, each control of the rail is glass. */
const glassOf = (chrome: ShellChrome) => (chrome === 'docked' ? undefined : 'glass')

/**
 * The rail: the root renders it as its last child, while `@host.renders`. It holds one set of
 * buttons for the page (`main`), one for the menu and one for a modal, and shows the set that
 * the machine names. In the system strip it has no background of its own.
 *
 * While the `ShellStack` that shows has depth, the main set starts with a Back control, named
 * `Back to` and the title of the page before. It takes the place of the app's own controls
 * (the `Toolbar` block), which come back at the first page.
 */
export const ShellToolbarRail: TOC<{ Args: { host: ShellHost } }> = <template>
  <aside
    class={{materialOf @host.chrome}}
    data-material="bar"
    data-jn-material={{glassOf @host.chrome}}
    aria-label={{t messages.shellToolbarLabel}}
    data-jn-shell-toolbar
    data-chrome={{@host.chrome}}
    data-test-jn="shell-toolbar"
    {{railSets @host.railSet}}
  >
    <div
      data-jn-shell-toolbar-inner
      data-jn-rail-set="main"
      data-back={{if @host.shell.stack.depth ""}}
    >
      {{#if @host.shell.stack.depth}}
        <RailButton
          @icon={{ChevronLeft}}
          @label={{t messages.shellBackTo (hash title=@host.shell.stack.previousTitle)}}
          data-jn-shell-back
          {{on "click" @host.shell.stack.back}}
        />
      {{/if}}
      {{@host.lead}}{{@host.items}}
    </div>
    {{@host.sets.menu}}{{@host.sets.modal}}
  </aside>
</template>

export interface ShellToolbarRegionSignature {
  Args: {
    /** Set by the root. */
    host: ShellHost
  }
  Blocks: {
    /** The app's own controls at the top of the rail: a menu trigger, a sidebar toggle. */
    default: []
  }
}

/**
 * A root's `Toolbar` region: its block goes to the top of the app's rail, and renders nothing
 * when the app has no rail. Put a control here and hide it in its usual place with the root's
 * `hasToolbar`.
 */
export const ShellToolbarRegion: TOC<ShellToolbarRegionSignature> = <template>
  {{#if @host.leadTarget}}
    {{#in-element @host.leadTarget insertBefore=null}}{{yield}}{{/in-element}}
  {{/if}}
</template>

export interface ShellToolbarItemsSignature {
  Blocks: {
    /** The page's main actions: `RailGroup`, `RailTabs`, `RailAction`, or plain `Button`s. */
    default: []
  }
}

/**
 * The page's main actions, for any route in any shell. When the app has a rail, they render in
 * its main set, under the app's own controls. Else they render in place:
 *
 *   <ShellToolbarItems>
 *     <RailAction @icon={{Plus}} @label="New post" {{on "click" this.newPost}} />
 *   </ShellToolbarItems>
 *
 * It finds the shell root around it through the DOM (`dom-context`). With no root, it renders
 * in place.
 */
export class ShellToolbarItems extends Component<ShellToolbarItemsSignature> {
  readonly marker = hasDocument() ? document.createTextNode('') : undefined

  get target(): HTMLElement | null {
    return (this.marker && provided(this.marker, ShellHost)?.target) ?? null
  }

  <template>
    {{this.marker}}
    {{#if this.target}}
      {{#in-element this.target insertBefore=null}}{{yield}}{{/in-element}}
    {{else}}
      {{yield}}
    {{/if}}
  </template>
}

export interface ShellMenuItemsSignature {
  Blocks: {
    /** The controls of the menu's rail set, after its trigger: `RailButton`, `RailAction`. */
    default: []
  }
}

/**
 * The controls that the rail shows while the app menu is open, for any route in the shell. They
 * render in the menu's rail set, after the trigger of the menu:
 *
 *   <ShellMenuItems>
 *     <RailButton @icon={{Settings}} @label="Settings" {{on "click" this.settings}} />
 *     <RailButton @icon={{Search}} @label="Search" @push={{true}} {{on "click" this.search}} />
 *     <RailAction @icon={{Camera}} @label="Camera" {{on "click" this.camera}} />
 *   </ShellMenuItems>
 *
 * The menu has a rail set only when it is a surface of the shell: with the rail in the system
 * strip and the phone closed. In each other posture this renders nothing, so put a control that
 * the app needs there in the menu itself too.
 *
 * A control that has the same name (or `@key`) in the same place as one of the page's set stays
 * where it is while the set changes. Give the page's `RailAction` again here, and the main
 * action does not move when the menu opens.
 */
export class ShellMenuItems extends Component<ShellMenuItemsSignature> {
  readonly marker = hasDocument() ? document.createTextNode('') : undefined

  get target(): HTMLElement | null {
    return (this.marker && provided(this.marker, ShellHost)?.menuTarget) ?? null
  }

  <template>
    {{this.marker}}
    {{#if this.target}}
      {{#in-element this.target insertBefore=null}}{{yield}}{{/in-element}}
    {{/if}}
  </template>
}

export interface ShellModalItemsSignature {
  Blocks: {
    /** The controls of the modal's rail set: `RailButton`, `RailGroup`, `RailTabs`, `RailAction`. */
    default: []
  }
}

/**
 * The controls that the rail shows while a modal is open, given from in the modal. Use it when
 * the content of the modal owns the state of its controls, such as the steps of a flow:
 *
 *   <shell.Modal @label="Capture" @open={{this.open}} @onOpenChange={{this.setOpen}} as |modal|>
 *     <ShellModalItems>
 *       <RailButton @icon={{ArrowLeft}} @label="Back" {{on "click" modal.close}} />
 *       <RailAction @icon={{Circle}} @label="Shutter" @push={{false}} {{on "click" this.shoot}} />
 *       <RailTabs @label="Steps" @value={{this.step}} @onValueChange={{this.setStep}} as |tabs|>
 *         <tabs.Tab @value="shoot" @icon={{Camera}} @label="Shoot" />
 *         <tabs.Tab @value="talk" @icon={{Mic}} @label="Talk" />
 *       </RailTabs>
 *     </ShellModalItems>
 *     …
 *   </shell.Modal>
 *
 * It renders only with the rail in the system strip. In each other posture it renders nothing,
 * so the modal keeps controls of its own for those. The `rail` block of the modal is the other
 * way to give the set, and that one also renders with no strip.
 */
export class ShellModalItems extends Component<ShellModalItemsSignature> {
  readonly marker = hasDocument() ? document.createTextNode('') : undefined

  get target(): HTMLElement | null {
    return (this.marker && provided(this.marker, ShellHost)?.modalTarget) ?? null
  }

  <template>
    {{this.marker}}
    {{#if this.target}}
      {{#in-element this.target insertBefore=null}}{{yield}}{{/in-element}}
    {{/if}}
  </template>
}

export interface UseShellSignature {
  Blocks: {
    /** The shell around it: its `machine`, `posture`, `chrome`, `captureStarted` and the rest. */
    default: [shell: ShellHost]
  }
}

/**
 * The shell around a routed page, for a component that the shell's own block does not reach:
 *
 *   <UseShell as |shell|>
 *     {{#if (eq shell.chrome "bar")}}<h1>Posts</h1>{{/if}}
 *   </UseShell>
 *
 * It needs a shell root around it.
 */
export const UseShell: TOC<UseShellSignature> = <template>
  <Consume @key={{ShellHost}} as |context|>{{yield context.data}}</Consume>
</template>

export interface ShellReadoutSignature {
  Element: HTMLParagraphElement
  Args: {
    /** Its name, for `ShellReadoutHarness` (`data-test-jn-name`). */
    name?: string
  }
}

/**
 * A debug line for a real device: put it in the content of an `AppShell`, and one screenshot
 * says what the rail holds. The rail can be empty on the device while a computer shows it.
 *
 *   <shell.Main>{{outlet}}<ShellReadout /></shell.Main>
 *
 *   rail closedPortrait page in382 out466 | main*:5@400,216/v1 menu:2@400,216/h1
 *
 * After `rail`: the posture, the surface on top (`page` for none), and `innerWidth` and
 * `outerWidth`. Then each rail set: its name, `*` when it is on, the number of its buttons, the
 * left and the top of the first one, and its visibility (`v` or `h`) and opacity. It reads the
 * shell again each 500 ms. A screen reader does not read it. Remove it when the fault is found.
 */
export const ShellReadout: TOC<ShellReadoutSignature> = <template>
  <p
    aria-hidden="true"
    data-jn-shell-readout
    data-test-jn="shell-readout"
    data-test-jn-name={{@name}}
    {{shellReadout}}
    ...attributes
  ></p>
</template>
