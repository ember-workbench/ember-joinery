import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { idFor } from '@ember-joinery/primitives/id'
import { t } from '@ember-joinery/primitives/i18n'
import { Provide } from '@ember-joinery/primitives/dom-context'
import { messages } from '../messages.ts'
import type { DevicePosture } from '@ember-joinery/primitives/device-posture'
import {
  shellRoot,
  type ShellCaptureKind,
  type ShellMachine,
} from '@ember-joinery/primitives/shell'
import {
  ShellToolbarHost,
  ShellToolbarRail,
  ShellToolbarRegion,
  type ShellChrome,
  type ShellRailBackdrop,
  type ShellToolbarMode,
} from './shell-toolbar.gts'
import { ShellMenu, ShellModal, ShellSheet, ShellTakeOver } from './shell-surface.gts'
import ShellSplash from './shell-splash.gts'

/**
 * How much the shell moves. `auto` follows the setting of the user (`prefers-reduced-motion`).
 * `reduced`: plain fades, no springs and no scale. `none`: a rail set changes in one frame.
 */
export type AppShellMotion = 'auto' | 'reduced' | 'none'

/** What the rail draws under its buttons: nothing, or a blurred mirror of the content. */
export type AppShellRailBackdrop = ShellRailBackdrop

/**
 * Where the sidebar and the aside start: `default` puts the header across the top, over both;
 * `alt` runs them the full height, with the header beside them.
 */
export type AppShellLayout = 'default' | 'alt'

/** What a bar draws where content scrolls under it: a line, a fade, or nothing. */
export type AppShellScrollEdge = 'hard' | 'soft' | 'none'

export interface AppShellBarSignature {
  Args: {
    /**
     * Whether it is a material (`jn-material`), so it turns to glass where the app asks for it
     * (`data-jn-material="glass"`). Default `true`.
     */
    material?: boolean
    /** What it draws where content scrolls under it. Default `hard`, a line. */
    scrollEdge?: AppShellScrollEdge
    /** The tag to render instead of the region's own. */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

export interface AppShellPaneSignature {
  Args: {
    /** Its name for assistive technology. Default `Main` for the sidebar, `Details` for the aside. */
    label?: string
    /** Whether it is a material (`jn-material`, the `sidebar` surface). Default `false`. */
    material?: boolean
    /** The tag to render instead of the region's own (`nav` for the sidebar, `aside`). */
    as?: TagName
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

export interface AppShellMainSignature {
  Args: {
    /** Set by the shell: the id its skip link goes to. */
    mainId: string
    /**
     * Set by the shell: whether the content is what scrolls. A scrolling region needs keyboard
     * access, so it is then in the tab order (`tabindex="0"`), and the arrow keys scroll it.
     */
    scrolls?: boolean
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

const edge = (value: AppShellScrollEdge | undefined): string | undefined =>
  value === 'none' ? undefined : (value ?? 'hard')

const materialClass = (material: boolean | undefined, fallback: boolean): string | undefined =>
  (material ?? fallback) ? 'jn-material' : undefined

const Header: TOC<AppShellBarSignature> = <template>
  <As
    @as={{if @as @as "header"}}
    class={{materialClass @material true}}
    data-material="bar"
    data-scroll-edge={{edge @scrollEdge}}
    data-jn-app-shell-header
    ...attributes
  >{{yield}}</As>
</template>

const Footer: TOC<AppShellBarSignature> = <template>
  <As
    @as={{if @as @as "footer"}}
    class={{materialClass @material true}}
    data-material="bar"
    data-scroll-edge={{edge @scrollEdge}}
    data-scroll-edge-side="top"
    data-jn-app-shell-footer
    ...attributes
  >{{yield}}</As>
</template>

const Sidebar: TOC<AppShellPaneSignature> = <template>
  <As
    @as={{if @as @as "nav"}}
    class={{materialClass @material false}}
    data-material="sidebar"
    data-material-blending="behind-window"
    aria-label={{if @label @label (t messages.appShellSidebarLabel)}}
    data-jn-app-shell-sidebar
    ...attributes
  >{{yield}}</As>
</template>

const Aside: TOC<AppShellPaneSignature> = <template>
  <As
    @as={{if @as @as "aside"}}
    class={{materialClass @material false}}
    data-material="sidebar"
    aria-label={{if @label @label (t messages.appShellAsideLabel)}}
    data-jn-app-shell-aside
    ...attributes
  >{{yield}}</As>
</template>

const Main: TOC<AppShellMainSignature> = <template>
  <main id={{@mainId}} tabindex={{if @scrolls "0" "-1"}} data-jn-app-shell-main ...attributes>
    {{yield}}
  </main>
</template>

/** What an app shell yields: its regions. */
export interface AppShellParts {
  /** The bar across the top: a `<header>`, sticky, and a material. */
  Header: typeof Header
  /** The navigation beside the content: a `<nav>` named `Main`. */
  Sidebar: typeof Sidebar
  /** The content: the page's `<main>`, which the skip link goes to. */
  Main: WithBoundArgs<typeof Main, 'mainId' | 'scrolls'>
  /** A pane after the content: an `<aside>` named `Details`. */
  Aside: typeof Aside
  /** The bar across the bottom: a `<footer>`, sticky, and a material. A phone's tab bar goes here. */
  Footer: typeof Footer
  /**
   * The rail at the right, on a screen with a system rail (see `@toolbar`): its block goes at
   * the top of the rail, over the page's `<ShellToolbarItems>`. It renders nothing elsewhere.
   */
  Toolbar: WithBoundArgs<typeof ShellToolbarRegion, 'host'>
  /** Whether the app has a rail, so a control in `Toolbar` can hide in its usual place. */
  hasToolbar: boolean
  /** The id of `Main`, for a link of your own to it. */
  mainId: string
  /** Where the controls of the app are: `rail`, `floating`, `docked` or `bar`. */
  chrome: ShellChrome
  /** The posture of the device: `devicePosture()` of the primitives. */
  posture: DevicePosture
  /**
   * Whether the page has room for a list and a detail side by side: open in landscape, with
   * the rail in the strip. See `ShellSplit`.
   */
  isSplit: boolean
  /** The shell's `ShellMachine`: what is open, the rail set, the splash, the capture. */
  machine: ShellMachine | undefined
  /**
   * The safe offset of the rail in the strip, in CSS pixels. `top` has the room for the larger
   * island while the app captures. Each is 0 with no strip. Put your own controls of the strip
   * between the two. In CSS: `--jn-rail-top` and `--jn-rail-bottom` on the shell.
   */
  railOffset: { top: number; bottom: number }
  /** A modal beside the rail: it covers the page only. See `ShellSheet`. */
  Sheet: typeof ShellSheet
  /** The whole screen, with no rail. See `ShellTakeOver`. */
  TakeOver: typeof ShellTakeOver
  /** The whole screen, with its own rail set. See `ShellModal`. */
  Modal: typeof ShellModal
  /** The menu of the app. See `ShellMenu`. `Sidebar` renders it for you. */
  Menu: typeof ShellMenu
  /** The splash: it covers the whole screen until the app is ready. */
  Splash: WithBoundArgs<typeof ShellSplash, 'host'>
  /**
   * Call it when the app turns its camera, microphone or screen capture on: the controls leave
   * room for the larger island. A page cannot see the island, but the app knows of its capture.
   */
  captureStarted: (kind?: ShellCaptureKind) => void
  /** Call it when the capture ends. */
  captureStopped: () => void
}

export interface AppShellSignature {
  Args: {
    /** Default `default`: the header over the sidebar. `alt` runs the sidebar the full height. */
    layout?: AppShellLayout
    /**
     * Whether it fills the window and only its content scrolls, under its bars, as an installed
     * app's does. Default `false`: the page scrolls, and the bars stick.
     */
    fullscreen?: boolean
    /**
     * Whether the content fades at the top and the bottom of its scroll box, so it goes soft
     * under the edges of the screen (`--jn-shell-scroll-fade`, 2.5rem). Default `false`. It
     * applies where the content scrolls in its own box: `@fullscreen`, and the rail in the strip.
     */
    scrollFade?: boolean
    /** Whether it starts with a link that skips to the content. Default `true`. */
    skipLink?: boolean
    /** The skip link's text. Default `Skip to main content`. */
    skipLinkLabel?: string
    /** Its name, for `AppShellHarness` (`data-test-jn-name`). */
    name?: string
    /**
     * Where its controls go. `auto` (default): what the device asks for, from `devicePosture()`:
     * a rail in the system strip (the installed app on the iPhone Duo), floating controls on a
     * phone with no strip, and in place on a desktop. `on`: always a rail, a column at the
     * right where there is no strip. `off`: always in place.
     */
    toolbar?: ShellToolbarMode
    /**
     * Whether the app has rendered, so the splash can go. Default `true`. Give `false` while
     * the app loads what its first screen needs.
     */
    ready?: boolean
    /**
     * What the rail in the system strip draws under its buttons. `none` (default): nothing, so
     * what is under the rail shows. `mirror`: a copy of the content beside it, turned over at
     * the page's edge, blurred and tinted (`--jn-shell-rail-mirror-tint`,
     * `--jn-shell-rail-mirror-blur`), so the rail looks like a part of the page. A surface can
     * make its own choice with the same argument.
     *
     * The mirror shows what is on top: the surface on top, else the content of the page. It
     * takes no layout room and moves with the scroll of the content.
     *
     * shortcut: the mirror is a second copy of the content's DOM (only real content of the
     * document paints in the strip), made again 250 ms after each change of the content. It
     * keeps each id and class, so it lays out as the content does; it is `inert` and
     * `aria-hidden`. A cloned `<canvas>` is blank: give a simpler element with
     * `@railBackdropSource`. Replace it when WebKit can paint an element in the strip.
     */
    railBackdrop?: AppShellRailBackdrop
    /**
     * What the mirror shows, in place of a copy of the whole content: an element, or a selector
     * in the shell. The edge of a `<video>` or an `<img>` is drawn in a `<canvas>`, each frame
     * for a video (a clone of a video does not play). Another element is cloned.
     */
    railBackdropSource?: Element | string
    /**
     * How much the shell moves. `auto` (default): the springs, and plain fades when the user
     * asks for reduced motion. `reduced`: always the plain fades. `none`: a rail set changes in
     * one frame, a press has no spring, and each surface has the plain fade.
     */
    motion?: AppShellMotion
  }
  Blocks: { default: [AppShellParts] }
  Element: HTMLDivElement
}

/**
 * The frame of an app: a header, a sidebar, the content, an aside and a footer, each a landmark,
 * in a grid. Joinery's own (shadcn/ui has no shell): Saas UI's and Mantine's `AppShell`, in
 * Joinery's terms. Render only the regions the app has.
 *
 *   <AppShell as |shell|>
 *     <shell.Header>Acme</shell.Header>
 *     <shell.Sidebar>…</shell.Sidebar>
 *     <shell.Main>{{outlet}}</shell.Main>
 *   </AppShell>
 *
 * Its first element is a link that skips to `Main`, shown when it has focus. Its bars keep clear
 * of the device's safe areas (`--jn-safe-top` and the rest), and are materials. It wraps the
 * app, so it is a wrapper for the harnesses (`data-test-jn-wrapper`), and its elements are
 * styled by `data-jn-app-shell-*` attributes. `--app-shell-header-height` and
 * `--app-shell-footer-height` (3.5rem each) set the bars' heights.
 *
 * The outermost app shell is also the shell of the device. It owns one `ShellMachine` and one
 * `devicePosture()` reader, and has two stacks. The content stack is the whole screen: the page,
 * and the surfaces that open over it (`shell.Sheet`, `shell.TakeOver`, `shell.Modal`,
 * `shell.Menu`). The rail stack holds the controls: `shell.Toolbar`, and each page's
 * `<ShellToolbarItems>`, with `RailButton`, `RailGroup`, `RailTabs` and `RailAction`.
 *
 * In the installed app on the iPhone Duo, the rail is in the system strip beside the page. The
 * shell is then in the document, as wide as the page and the strip, and one screen tall: the
 * document does not scroll, and the content scrolls in its own box, as with `@fullscreen`. Do
 * not set `overflow` on `<html>` or `<body>`: that clips the strip. A touch in the strip gets to
 * the page with `<html>` as its target, so the shell finds the control by its rectangle. The
 * page needs the viewport of `SHELL_VIEWPORT`.
 *
 * Open in landscape, the strip is there too, but the menu button is at the top left of the
 * page: the `Toolbar` block floats there, and the rail holds the page's controls.
 *
 * On a phone with no strip, the same controls float on the content. On a desktop, they are
 * standard controls in place: put them in your `shell.Header`.
 *
 * The order of a rail set is the order of the lab that it copies: the menu button, then the
 * page's commands (a `RailGroup`, with no `@push`) directly under it, then the free room, then
 * the `RailTabs` and the `RailAction` at the bottom. Give the menu's rail set its controls with
 * `<ShellMenuItems>`.
 */
export default class AppShell extends Component<AppShellSignature> {
  toolbar = new ShellToolbarHost(this, () => this.args.toolbar ?? 'auto', {
    shell: true,
    railBackdrop: () => this.args.railBackdrop,
    motion: () => this.args.motion,
  })

  /** The outermost app shell owns the stacks: an app shell inside it renders none. */
  get isShell(): boolean {
    return this.toolbar.shell === this.toolbar
  }

  /** Whether the content is what scrolls: `@fullscreen`, and always with the rail in the strip. */
  get scrolls(): boolean {
    return Boolean(this.args.fullscreen) || this.toolbar.layout === 'rail'
  }

  get mainId(): string {
    return idFor(this, 'main')
  }

  /** Moves focus to the content, as the link's fragment would in a page with no router. */
  skip = (event: Event): void => {
    const main = (event.currentTarget as HTMLElement).ownerDocument.getElementById(this.mainId)
    if (!main) return
    event.preventDefault()
    main.focus()
    main.scrollIntoView({ block: 'start' })
  }

  <template>
    <div
      data-jn-app-shell
      data-layout={{if @layout @layout "default"}}
      data-fullscreen={{if @fullscreen ""}}
      data-scroll-fade={{if @scrollFade ""}}
      data-test-jn="app-shell"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{shellRoot
        this.toolbar
        ready=(notFalse @ready)
        fullscreen=(isTrue @fullscreen)
        mirrorSource=@railBackdropSource
      }}
    >
      {{#unless (isFalse @skipLink)}}
        <a href="#{{this.mainId}}" data-jn-app-shell-skip-link {{on "click" this.skip}}>{{if
            @skipLinkLabel
            @skipLinkLabel
            (t messages.appShellSkipToMain)
          }}</a>
      {{/unless}}
      {{this.toolbar.marker}}
      <Provide @data={{this.toolbar}} @key={{ShellToolbarHost}} @element={{false}}>
        {{yield
          (hash
            Header=Header
            Sidebar=Sidebar
            Main=(component Main mainId=this.mainId scrolls=this.scrolls)
            Aside=Aside
            Footer=Footer
            Toolbar=(component ShellToolbarRegion host=this.toolbar)
            hasToolbar=this.toolbar.hasToolbar
            mainId=this.mainId
            chrome=this.toolbar.chrome
            posture=this.toolbar.posture
            isSplit=this.toolbar.isSplit
            machine=this.toolbar.machine
            railOffset=this.toolbar.railOffset
            Sheet=ShellSheet
            TakeOver=ShellTakeOver
            Modal=ShellModal
            Menu=ShellMenu
            Splash=(component ShellSplash host=this.toolbar)
            captureStarted=this.toolbar.captureStarted
            captureStopped=this.toolbar.captureStopped
          )
        }}
      </Provide>
      {{#if this.isShell}}{{this.toolbar.surfaces}}{{/if}}
      {{#if this.toolbar.renders}}<ShellToolbarRail @host={{this.toolbar}} />{{/if}}
      {{#if this.isShell}}{{this.toolbar.overlay}}{{/if}}
    </div>
  </template>
}

function isFalse(value: unknown): boolean {
  return value === false
}

function notFalse(value: unknown): boolean {
  return value !== false
}

function isTrue(value: unknown): boolean {
  return value === true
}
