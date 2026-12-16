import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import type { WithBoundArgs } from '@glint/template'
import { Provide } from '@ember-joinery/primitives/dom-context'
import {
  ShellToolbarHost,
  ShellToolbarRail,
  ShellToolbarRegion,
  type ShellToolbarMode,
} from './shell-toolbar.gts'

/**
 * What kind of window it is: `window` is sized by its container, `settings` has a fixed width
 * and the height of its content, `panel` is a small utility panel with a stronger shadow, and
 * `hud` is a dark translucent panel (the `hud` material).
 */
export type WindowFrameVariant = 'window' | 'settings' | 'panel' | 'hud'

export interface WindowFrameRegionSignature {
  Blocks: { default: [] }
  Element: HTMLDivElement
}

const TitleBarRegion: TOC<WindowFrameRegionSignature> = <template>
  <div data-jn-window-frame-title-bar ...attributes>{{yield}}</div>
</template>

const Sidebar: TOC<WindowFrameRegionSignature> = <template>
  <div
    class="jn-material"
    data-material="sidebar"
    data-material-blending="behind-window"
    data-jn-window-frame-sidebar
    ...attributes
  >{{yield}}</div>
</template>

const Body: TOC<WindowFrameRegionSignature> = <template>
  <div data-jn-window-frame-body ...attributes>{{yield}}</div>
</template>

const StatusBarRegion: TOC<WindowFrameRegionSignature> = <template>
  <div data-jn-window-frame-status-bar ...attributes>{{yield}}</div>
</template>

/** What a window frame yields: its regions. Each one only places its content. */
export interface WindowFrameParts {
  /** The top row. Put a `<TitleBar>` in it. */
  TitleBar: typeof TitleBarRegion
  /** The pane beside the body: a material (`sidebar`) that scrolls. Its content sets its width. */
  Sidebar: typeof Sidebar
  /** The content. It scrolls. */
  Body: typeof Body
  /** The bottom row. Put a `<StatusBar>` in it. */
  StatusBar: typeof StatusBarRegion
  /**
   * The rail at the right, with `@fill` on a screen with a system rail (see `@toolbar`): its
   * block goes at the top of the rail, over the page's `<ShellToolbarItems>`.
   */
  Toolbar: WithBoundArgs<typeof ShellToolbarRegion, 'host'>
  /** Whether the app has a rail, so a control in `Toolbar` can hide in its usual place. */
  hasToolbar: boolean
}

export interface WindowFrameSignature {
  Args: {
    /** Default `window`. */
    variant?: WindowFrameVariant
    /**
     * Whether it fills the viewport (100dvh) with no radius, no border and no shadow: the root
     * of an Electron or Tauri app, or of an installed PWA. Default `false`: a window in the
     * page, sized by its container.
     */
    fill?: boolean
    /**
     * Whether the sidebar runs the full height, beside the title bar and the status bar, as a
     * macOS full-height sidebar does. Default `false`: the sidebar is under the title bar.
     */
    fullHeightSidebar?: boolean
    /** Whether it has the inactive look: a lighter shadow, and a dimmed `<TitleBar>`. */
    inactive?: boolean
    /**
     * The id of the element that names the window, usually the title (`aria-labelledby`).
     * Without it, give the frame an `aria-label`.
     */
    titleId?: string
    /** Its name, for `WindowFrameHarness` (`data-test-jn-name`). */
    name?: string
    /**
     * With `@fill`, when it renders the rail at the right: `auto` (default) on a screen with a
     * system rail (the iPhone Duo outer screen, in portrait), `on` always, `off` never. A window
     * in a page (no `@fill`) never has one.
     */
    toolbar?: ShellToolbarMode
  }
  Blocks: { default: [WindowFrameParts] }
  Element: HTMLElement
}

const isHud = (variant: WindowFrameVariant | undefined): boolean => variant === 'hud'

/**
 * A frame that looks and behaves as a desktop window: a title bar, a sidebar, a body and a
 * status bar in a grid. Joinery's own (shadcn/ui has none). Use it for a mock window in a
 * page, or with `@fill={{true}}` as the root of an Electron or Tauri app.
 *
 *   <WindowFrame @titleId="mail-title" as |frame|>
 *     <frame.TitleBar>
 *       <TitleBar as |bar|><bar.Title id="mail-title">Mail</bar.Title></TitleBar>
 *     </frame.TitleBar>
 *     <frame.Sidebar>…</frame.Sidebar>
 *     <frame.Body>…</frame.Body>
 *     <frame.StatusBar><StatusBar as |bar|>…</StatusBar></frame.StatusBar>
 *   </WindowFrame>
 *
 * It is a labelled `<section>` (a region), not a dialog: it does not trap focus. A `<header>` or
 * a `<footer>` in a `<section>` is not a page landmark, so two windows do not make two banners. It wraps the app, so it is a
 * wrapper for the harnesses (`data-test-jn-wrapper`), and its elements are styled by
 * `data-jn-window-frame-*` attributes. A HUD has the `dark` class, so its content is dark in
 * both schemes.
 */
export default class WindowFrame extends Component<WindowFrameSignature> {
  toolbar = new ShellToolbarHost(this, () =>
    this.args.fill ? (this.args.toolbar ?? 'auto') : 'never',
  )

  <template>
    <section
      aria-labelledby={{@titleId}}
      class={{if (isHud @variant) "dark jn-material"}}
      data-material={{if (isHud @variant) "hud"}}
      data-jn-window-frame
      data-variant={{if @variant @variant "window"}}
      data-fill={{if @fill ""}}
      data-full-height-sidebar={{if @fullHeightSidebar ""}}
      data-inactive={{if @inactive ""}}
      data-test-jn="window-frame"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
    >{{this.toolbar.marker}}<Provide
        @data={{this.toolbar}}
        @key={{ShellToolbarHost}}
        @element={{false}}
      >{{yield
          (hash
            TitleBar=TitleBarRegion
            Sidebar=Sidebar
            Body=Body
            StatusBar=StatusBarRegion
            Toolbar=(component ShellToolbarRegion host=this.toolbar)
            hasToolbar=this.toolbar.hasToolbar
          )
        }}</Provide>{{#if this.toolbar.renders}}<ShellToolbarRail
          @host={{this.toolbar}}
        />{{/if}}</section>
  </template>
}
