import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { on } from '@ember/modifier'
import { registerDestructor } from '@ember/destroyable'
import { isTesting } from '@ember/debug'
import { renderSettled } from '@ember/renderer'
import type { TOC } from '@ember/component/template-only'
import type Owner from '@ember/owner'
import type RouterService from '@ember/routing/router-service'
import type Transition from '@ember/routing/transition'
import type { WithBoundArgs } from '@glint/template'
import { ChevronLeft } from 'lucide'
import { isUndefined } from '@sindresorhus/is'
import { isRTL } from '@ember-joinery/primitives/direction'
import { t } from '@ember-joinery/primitives/i18n'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import { findOwner } from '@ember-joinery/primitives/store'
import Button from './button.gts'
import Icon from './icon.gts'
import { messages } from '../messages.ts'

/** Which way the last change of depth went: `push` to a deeper screen, `pop` back from one. */
export type NavigationStackDirection = 'push' | 'pop'

/**
 * When a swipe from the inline-start edge goes back: `auto` only in an installed app (in a
 * browser tab the browser's own back gesture stays in control), `true` always, `false` never.
 */
export type NavigationStackEdgeSwipe = 'auto' | boolean

/** How far from the inline-start edge a swipe can start, and how far it moves to go back. */
const EDGE = 20
const SWIPE = 80

/** A document runs one view transition at a time, so every stack shares this. */
let running = false

const withoutIndex = (name: string): string => name.replace(/(^|\.)index$/, '')

/**
 * Which way the depth last changed. It is a memory and not tracked state: for the same depths
 * in the same order it gives the same answer, so the template can ask in each render.
 */
class Direction {
  #depth: number | undefined
  #direction: NavigationStackDirection = 'push'

  of(depth: number): NavigationStackDirection {
    if (this.#depth !== undefined && depth !== this.#depth) {
      this.#direction = depth < this.#depth ? 'pop' : 'push'
    }
    this.#depth = depth
    return this.#direction
  }
}

/** How many route segments `name` is below `root` (the application, without one). */
function depthOf(name: string | null | undefined, root: string | undefined): number {
  const route = withoutIndex(name ?? '')
  if (!root) return route ? route.split('.').length : 0
  return route.startsWith(`${root}.`) ? route.slice(root.length + 1).split('.').length : 0
}

/** Whether the browser has view transitions and the user takes motion. */
function canAnimate(): boolean {
  // A test's settled() cannot wait for the browser to start a view transition: none in a test.
  if (isTesting() || !('startViewTransition' in document)) return false
  return !matchMedia('(prefers-reduced-motion: reduce)').matches
}

/** Whether the app runs as an installed app: a standalone PWA, or an Electron or Tauri window. */
function isStandalone(): boolean {
  if (isUndefined(globalThis.matchMedia)) return false // A render on a server.
  return (
    matchMedia('(display-mode: standalone)').matches ||
    (navigator as Navigator & { standalone?: boolean }).standalone === true ||
    navigator.userAgent.includes('Electron') ||
    '__TAURI_INTERNALS__' in window ||
    '__TAURI__' in window
  )
}

export interface NavigationStackBackButtonSignature {
  Args: {
    /** Its text. Default `Back`. */
    label?: string
    /** Whether it renders on the first screen too. Default `false`: only when there is a back. */
    always?: boolean
    /** Set by the stack: whether there is a screen to go back to. */
    canGoBack: boolean
    /** Set by the stack: goes back. */
    back: () => void
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

const BackButton: TOC<NavigationStackBackButtonSignature> = <template>
  {{#if (either @always @canGoBack)}}
    <Button
      @variant="ghost"
      @size="sm"
      type="button"
      data-jn-navigation-stack-back
      ...attributes
      {{on "click" @back}}
    >
      <Icon @icon={{ChevronLeft}} data-icon="inline-start" class="jn-rtl-flip" />
      {{if @label @label (t messages.navigationStackBack)}}
    </Button>
  {{/if}}
</template>

function either(a: unknown, b: unknown): boolean {
  return Boolean(a) || Boolean(b)
}

/** What a navigation stack yields. */
export interface NavigationStackParts {
  /** How many screens are below the current screen: 0 on the first screen. */
  depth: number
  /** Whether there is a screen to go back to: `depth` is more than 0. */
  canGoBack: boolean
  /** Goes back: `@onBack`, or a transition to the parent route of the current route. */
  back: () => void
  /** Which way the last change of depth went. */
  direction: NavigationStackDirection
  /** A ghost `Button` with a chevron that calls `back`. It renders only when `canGoBack`. */
  BackButton: WithBoundArgs<typeof BackButton, 'canGoBack' | 'back'>
}

export interface NavigationStackSignature {
  Args: {
    /**
     * The route that is the first screen of the stack, such as `contacts`. The depth is the
     * number of route segments below it; a last `index` does not count. Default: the
     * application route.
     */
    root?: string
    /** The depth, controlled, for a stack without routes (in a sheet). It replaces the router's. */
    depth?: number
    /** Called to go back, in place of the transition to the parent route. */
    onBack?: () => void
    /** Whether a change of depth between routes runs in a view transition. Default `true`. */
    animated?: boolean
    /** When a swipe from the inline-start edge goes back. Default `auto`: in an installed app. */
    edgeSwipe?: NavigationStackEdgeSwipe
    /** Its name, for `NavigationStackHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: {
    /** The screens: the `{{outlet}}`, with the stack's state and its back button. */
    default: [NavigationStackParts]
  }
  Element: HTMLDivElement
}

/**
 * Push and pop navigation, as SwiftUI's `NavigationStack`, where the nested routes are the
 * stack. Joinery's own (shadcn/ui has none). A deep link and the browser's back button work,
 * because the router owns the state.
 *
 *   <NavigationStack @root="contacts" as |stack|>
 *     <stack.BackButton />
 *     {{outlet}}
 *   </NavigationStack>
 *
 * Where the browser has View Transitions and the user did not ask for reduced motion, a change
 * of depth slides the old screen out and the new screen in. For that, the stack aborts the
 * transition and tries it again inside the view transition, so the browser can draw the old
 * screen first. The root has `data-transitioning` only during that view transition, so a view
 * transition of the app, or of a different stack, does not slide this stack.
 * `@animated={{false}}` leaves the transition alone, and so does a test.
 *
 * It wraps the screens, so it is a wrapper for the harnesses (`data-test-jn-wrapper`), and its
 * elements are styled by `data-jn-navigation-stack-*` attributes.
 */
export default class NavigationStack extends Component<NavigationStackSignature> {
  #direction = new Direction()
  #swipeFrom: number | undefined
  #root: HTMLElement | undefined

  /** @internal Keeps the root, which has `data-transitioning` during a view transition. */
  setup: PartModifier = part(() => ({ element: element => void (this.#root = element) }))

  constructor(owner: Owner, args: NavigationStackSignature['Args']) {
    super(owner, args)
    const router = this.router
    router?.on('routeWillChange', this.#animate)
    registerDestructor(this, () => router?.off('routeWillChange', this.#animate))
  }

  /** The app's router. A test that renders the component alone has one that never started. */
  get router(): RouterService | undefined {
    return findOwner(this)?.lookup('service:router') as RouterService | undefined
  }

  get depth(): number {
    return this.args.depth ?? depthOf(this.router?.currentRouteName, this.args.root)
  }

  get canGoBack(): boolean {
    return this.depth > 0
  }

  /** Follows the depth, so it is correct in the same render as the new screen. */
  get direction(): NavigationStackDirection {
    return this.#direction.of(this.depth)
  }

  get edgeSwipe(): boolean {
    const edgeSwipe = this.args.edgeSwipe ?? 'auto'
    return edgeSwipe === 'auto' ? isStandalone() : edgeSwipe
  }

  back = (): void => {
    if (this.args.onBack) return this.args.onBack()
    const route = withoutIndex(this.router?.currentRouteName ?? '')
    if (!this.canGoBack || !route) return
    // The parent's dynamic segments stay: the router keeps the models of the active routes.
    this.router?.transitionTo(route.includes('.') ? route.replace(/\.[^.]*$/, '') : 'application')
  }

  /** Whether a transition goes between two depths of the stack, which the routes set. */
  #changesDepth({ from, to }: Transition): boolean {
    const { root, animated, depth } = this.args
    if (animated === false || depth !== undefined || !from || !to) return false
    return depthOf(from.name, root) !== depthOf(to.name, root)
  }

  /** Runs a change of depth between two routes of the stack inside a view transition. */
  #animate = (transition: Transition): void => {
    if (running || !this.#changesDepth(transition) || !canAnimate()) return
    running = true
    // The CSS gives the content its view transition name, and the slide, only with this.
    const element = this.#root
    element?.setAttribute('data-transitioning', '')
    transition.abort()
    const viewTransition = document.startViewTransition(async () => {
      try {
        await transition.retry().followRedirects()
      } catch {
        // An abort or an error: the view transition ends with the screen that is there.
      }
      await renderSettled()
    })
    // `ready` rejects when the browser skips the animation (a hidden page): the change is done.
    viewTransition.ready.catch(() => {})
    void viewTransition.finished.finally(() => {
      running = false
      element?.removeAttribute('data-transitioning')
    })
  }

  swipeStart = (event: PointerEvent): void => {
    this.#swipeFrom = undefined
    if (!this.edgeSwipe || !this.canGoBack || event.pointerType === 'mouse') return
    const root = event.currentTarget as HTMLElement
    const { left, right } = root.getBoundingClientRect()
    const fromEdge = isRTL(root) ? right - event.clientX : event.clientX - left
    if (fromEdge >= 0 && fromEdge <= EDGE) this.#swipeFrom = event.clientX
  }

  swipeMove = (event: PointerEvent): void => {
    if (this.#swipeFrom === undefined) return
    const moved = event.clientX - this.#swipeFrom
    if ((isRTL(event.currentTarget as HTMLElement) ? -moved : moved) <= SWIPE) return
    this.#swipeFrom = undefined
    this.back()
  }

  swipeEnd = (): void => {
    this.#swipeFrom = undefined
  }

  <template>
    <div
      data-jn-navigation-stack
      data-depth={{this.depth}}
      data-direction={{this.direction}}
      data-edge-swipe={{if this.edgeSwipe ""}}
      data-animated={{if (isFalse @animated) "false"}}
      data-test-jn="navigation-stack"
      data-test-jn-wrapper
      data-test-jn-name={{@name}}
      ...attributes
      {{this.setup}}
      {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- A drag starts when the pointer goes down. }}
      {{on "pointerdown" this.swipeStart}}
      {{on "pointermove" this.swipeMove}}
      {{on "pointerup" this.swipeEnd}}
      {{on "pointercancel" this.swipeEnd}}
    >
      <div data-jn-navigation-stack-content>
        {{yield
          (hash
            depth=this.depth
            canGoBack=this.canGoBack
            back=this.back
            direction=this.direction
            BackButton=(component BackButton canGoBack=this.canGoBack back=this.back)
          )
        }}
      </div>
    </div>
  </template>
}

function isFalse(value: unknown): boolean {
  return value === false
}
