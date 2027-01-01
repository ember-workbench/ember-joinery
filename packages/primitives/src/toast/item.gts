import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { isDestroyed, isDestroying, registerDestructor } from '@ember/destroyable'
import { buildWaiter } from '@ember/test-waiters'
import { modifier } from 'ember-modifier'
import type { TOC } from '@ember/component/template-only'
import type Owner from '@ember/owner'
import type { ComponentLike } from '@glint/template'
import { CloseIcon, Loader, iconFor } from './icons.gts'
import { styles } from './styles.ts'
import type {
  SwipeDirection,
  ToastAction,
  ToastClassnames,
  ToastContent,
  ToastIcons,
  ToastPosition,
  ToastStyle,
  ToastT,
} from './state.ts'
import { t } from '../i18n.ts'
import { messages } from '../messages.ts'
import { isFunction, isObject, isString } from '@sindresorhus/is'
import {
  GestureState,
  LifeState,
  TIME_BEFORE_UNMOUNT,
  toastLife,
  toastTimer,
} from '../-private/toast.ts'

// sonner 2.0.7's `Toast` (MIT, (c) 2023 Emil Kowalski; the notice is in state.ts): one toast in
// a Toaster's list, with its timer, its place in the stack and its swipe to dismiss.

const waiter = buildWaiter('@ember-joinery/primitives:toast')

/** How long a toast shows, in milliseconds, unless told otherwise (sonner's `TOAST_LIFETIME`). */
export const TOAST_LIFETIME = 4000
/** How far, in pixels, a swipe must go to dismiss a toast (sonner's `SWIPE_THRESHOLD`). */
export const SWIPE_THRESHOLD = 45
export { TIME_BEFORE_UNMOUNT }

/** A toast's measured height, which the toasts below it in the stack are placed by. */
export interface ToastHeight {
  toastId: ToastT['id']
  height: number
  position: ToastPosition | undefined
}

/** What a toast tells its Toaster: its height, and when it has animated out. */
export interface ToastHost {
  setHeights(update: (heights: readonly ToastHeight[]) => readonly ToastHeight[]): void
  removeToast(toast: ToastT): void
}

export interface ToastItemSignature {
  Element: HTMLLIElement
  Args: {
    toast: ToastT
    index: number
    /** How many toasts share its position, for its `z-index`. */
    count: number
    heights: readonly ToastHeight[]
    host: ToastHost
    position: ToastPosition
    expanded: boolean
    interacting: boolean
    documentHidden: boolean
    gap: number
    visibleToasts: number
    expandByDefault: boolean
    invert: boolean | undefined
    richColors: boolean | undefined
    closeButton: boolean | undefined
    duration: number | undefined
    className: string | undefined
    descriptionClassName: string | undefined
    classNames: ToastClassnames | undefined
    style: ToastStyle | undefined
    unstyled: boolean | undefined
    cancelButtonStyle: ToastStyle | undefined
    actionButtonStyle: ToastStyle | undefined
    closeButtonAriaLabel: string | undefined
    icons: ToastIcons | undefined
    swipeDirections: SwipeDirection[] | undefined
  }
}

type SwipeOut = 'left' | 'right' | 'up' | 'down'

function cn(...classes: (string | undefined | false)[]): string | undefined {
  const joined = classes.filter(Boolean).join(' ')
  return joined || undefined
}

const bool = (value: boolean): 'true' | 'false' => (value ? 'true' : 'false')

/** An optional boolean as React renders it on a `data-` attribute: left off when unset. */
const optional = (value: boolean | undefined): 'true' | 'false' | undefined =>
  value === undefined ? undefined : bool(value)

function isAction(action: ToastAction | ComponentLike | undefined): action is ToastAction {
  return isObject(action) && !isFunction(action) && 'label' in action
}

function defaultSwipeDirections(position: ToastPosition): SwipeDirection[] {
  const [y, x] = position.split('-') as [SwipeDirection, SwipeDirection | 'center']
  const directions: SwipeDirection[] = []
  if (y) directions.push(y)
  if (x && x !== ('center' as string)) directions.push(x as SwipeDirection)
  return directions
}

/** The axis that a pointer moves along, once it has moved more than a pixel. */
function directionOf(xDelta: number, yDelta: number): 'x' | 'y' | null {
  if (Math.abs(xDelta) <= 1 && Math.abs(yDelta) <= 1) return null
  return Math.abs(xDelta) > Math.abs(yDelta) ? 'x' : 'y'
}

/** Against an allowed direction, the toast follows the pointer less and less. */
function dampened(delta: number): number {
  const value = delta * (1 / (1.5 + Math.abs(delta) / 20))
  return Math.abs(value) < Math.abs(delta) ? value : delta
}

/** How far a toast goes on one axis, where it may go `back` (left, top) or `forward`, or neither. */
function swipeAmount(delta: number, back: boolean, forward: boolean): number {
  if (!back && !forward) return 0
  return (back && delta < 0) || (forward && delta > 0) ? delta : dampened(delta)
}

/** Runs `callback` once the render is over: a render can't change state it has read. */
function afterRender(owner: object, callback: () => void): void {
  const token = waiter.beginAsync()
  queueMicrotask(() => {
    try {
      if (!isDestroying(owner) && !isDestroyed(owner)) callback()
    } finally {
      waiter.endAsync(token)
    }
  })
}

/**
 * A toast's height with its content laid out in full, as sonner measures it (with `height:
 * auto`): its layout height, which a collapsed stack's scaling doesn't change, so toasts made
 * together measure as each would alone in front.
 */
function naturalHeight(element: HTMLElement): number {
  const original = element.style.height
  element.style.height = 'auto'
  const height = Number.parseFloat(getComputedStyle(element).height) || 0
  element.style.height = original
  return height
}

const notLoading = (type: string | undefined): boolean => type !== 'loading'

const text = (content: ToastContent | undefined): string | undefined =>
  isString(content) ? content : undefined

const component = (content: ToastContent | undefined): ComponentLike | undefined =>
  content === undefined || isString(content) ? undefined : content

/** The parts of a toast, which read it from its component. */
interface ToastPartSignature {
  Args: { item: ToastItem }
}

/** Its close button. */
const ToastCloseButton: TOC<ToastPartSignature> = <template>
  {{#if @item.showCloseButton}}
    <button
      type="button"
      aria-label={{if
        @item.args.closeButtonAriaLabel
        @item.args.closeButtonAriaLabel
        (t messages.toastClose)
      }}
      data-disabled={{bool @item.disabled}}
      data-close-button="true"
      class={{@item.part "closeButton"}}
      data-test-jn-part="close"
      {{on "click" @item.onClose}}
    ><@item.CloseIcon /></button>
  {{/if}}
</template>

/** Its icon: the loading spinner, and what comes after it. */
const ToastIcon: TOC<ToastPartSignature> = <template>
  {{#if @item.showIcon}}
    <div data-icon="" class={{@item.part "icon"}} data-test-jn-part="icon">
      {{#if @item.showLoader}}
        {{#if @item.toast.icon}}
          <@item.toast.icon />
        {{else if @item.LoadingIcon}}
          <div
            class={{@item.part "loader" "sonner-loader"}}
            data-visible={{bool @item.loaderVisible}}
          ><@item.LoadingIcon /></div>
        {{else}}
          <Loader @class={{@item.loaderClass}} @visible={{@item.loaderVisible}} />
        {{/if}}
      {{/if}}
      {{#if (notLoading @item.type)}}
        {{#if @item.Icon}}<@item.Icon />{{/if}}
      {{/if}}
    </div>
  {{/if}}
</template>

/** Its title and its description. */
const ToastText: TOC<ToastPartSignature> = <template>
  <div data-content="" class={{@item.part "content"}}>
    <div data-title="" class={{@item.part "title"}} data-test-jn-part="title">
      {{#if @item.toast.component}}
        <@item.toast.component @id={{@item.toast.id}} @dismiss={{@item.deleteToast}} />
      {{else if @item.Title}}
        <@item.Title />
      {{else}}
        {{@item.titleText}}
      {{/if}}
    </div>
    {{#if @item.toast.description}}
      <div data-description="" class={{@item.descriptionClass}} data-test-jn-part="description">
        {{#if @item.Description}}<@item.Description />{{else}}{{@item.descriptionText}}{{/if}}
      </div>
    {{/if}}
  </div>
</template>

/** Its cancel button, or your own component. */
const ToastCancel: TOC<ToastPartSignature> = <template>
  {{#if @item.Cancel}}
    <@item.Cancel />
  {{else if @item.cancel}}
    <button
      type="button"
      data-button="true"
      data-cancel="true"
      class={{@item.part "cancelButton"}}
      data-test-jn-part="cancel"
      {{styles @item.cancelStyle}}
      {{on "click" (fn @item.onCancel @item.cancel)}}
    >{{@item.cancel.label}}</button>
  {{/if}}
</template>

/** Its action button, or your own component. */
const ToastActionButton: TOC<ToastPartSignature> = <template>
  {{#if @item.Action}}
    <@item.Action />
  {{else if @item.action}}
    <button
      type="button"
      data-button="true"
      data-action="true"
      class={{@item.part "actionButton"}}
      data-test-jn-part="action"
      {{styles @item.actionStyle}}
      {{on "click" (fn @item.onAction @item.action)}}
    >{{@item.action.label}}</button>
  {{/if}}
</template>

export class ToastItem extends Component<ToastItemSignature> {
  @tracked swipeOutDirection: SwipeOut | null = null
  @tracked offsetBeforeRemove = 0
  @tracked initialHeight = 0

  #element: HTMLLIElement | undefined
  #swipeDirection: 'x' | 'y' | null = null
  #dragStart: number | null = null
  #pointerStart: { x: number; y: number } | null = null
  #deleted = false

  chart = toastLife(this, this)
  timer = toastTimer(this, this)

  constructor(owner: Owner, args: ToastItemSignature['Args']) {
    super(owner, args)
    registerDestructor(this, () => {
      const id = this.args.toast.id
      const host = this.args.host
      queueMicrotask(() => host.setHeights(heights => heights.filter(h => h.toastId !== id)))
    })
  }

  get toast(): ToastT {
    return this.args.toast
  }

  get mounted(): boolean {
    return !this.chart.matches(LifeState.Measuring)
  }

  get removed(): boolean {
    return this.chart.matches(LifeState.Removing) || this.chart.matches(LifeState.Removed)
  }

  get swiping(): boolean {
    return !this.chart.matches(GestureState.Idle)
  }

  get isSwiped(): boolean {
    return this.chart.matches(GestureState.Swiping) || this.chart.matches(GestureState.SwipedOut)
  }

  get swipeOut(): boolean {
    return this.chart.matches(GestureState.SwipedOut)
  }

  get type() {
    return this.toast.type
  }

  get isFront(): boolean {
    return this.args.index === 0
  }

  get isVisible(): boolean {
    return this.args.index + 1 <= this.args.visibleToasts
  }

  get dismissible(): boolean {
    return this.toast.dismissible !== false
  }

  get isPromise(): boolean {
    return Boolean(this.toast.promise)
  }

  get disabled(): boolean {
    return this.type === 'loading'
  }

  get duration(): number {
    return this.toast.duration || this.args.duration || TOAST_LIFETIME
  }

  get y(): string {
    return this.args.position.split('-')[0]!
  }

  get x(): string {
    return this.args.position.split('-')[1]!
  }

  /** Where its height is in the stack (sonner's `heightIndex`, `-1` before it is measured). */
  get heightIndex(): number {
    return this.args.heights.findIndex(height => height.toastId === this.toast.id) || 0
  }

  get toastsHeightBefore(): number {
    return this.args.heights.reduce(
      (sum, height, index) => (index >= this.heightIndex ? sum : sum + height.height),
      0,
    )
  }

  /** How far it sits from the front of an expanded stack, in pixels. */
  get offset(): number {
    return this.heightIndex * this.args.gap + this.toastsHeightBefore
  }

  get classes(): string | undefined {
    const { classNames } = this.args
    const own = this.toast.classNames
    const type = this.type as keyof ToastClassnames | undefined
    return cn(
      this.args.className,
      this.toast.className,
      classNames?.toast,
      own?.toast,
      classNames?.default,
      type && classNames?.[type],
      type && own?.[type],
    )
  }

  get richColors(): 'true' | 'false' | undefined {
    return optional(this.toast.richColors ?? this.args.richColors)
  }

  get styled(): 'true' | 'false' {
    return bool(!(this.toast.component || this.toast.unstyled || this.args.unstyled))
  }

  get invert(): 'true' | 'false' | undefined {
    return optional(this.toast.invert || this.args.invert || undefined)
  }

  get expanded(): 'true' | 'false' {
    return bool(this.args.expanded || (this.args.expandByDefault && this.mounted))
  }

  get vars(): ToastStyle {
    const { index, count } = this.args
    return {
      '--index': String(index),
      '--toasts-before': String(index),
      '--z-index': String(count - index),
      '--offset': `${this.removed ? this.offsetBeforeRemove : this.offset}px`,
      '--initial-height': this.args.expandByDefault ? 'auto' : `${this.initialHeight}px`,
      ...this.args.style,
      ...this.toast.style,
    }
  }

  get showCloseButton(): boolean {
    const closeButton = this.toast.closeButton ?? this.args.closeButton
    return Boolean(closeButton && !this.toast.component && this.type !== 'loading')
  }

  get CloseIcon(): ComponentLike {
    return this.args.icons?.close ?? CloseIcon
  }

  get showIcon(): boolean {
    const { toast, type } = this
    const icons = this.args.icons as Record<string, ComponentLike | null | undefined> | undefined
    return Boolean(
      (type || toast.icon || toast.promise) &&
      toast.icon !== null &&
      (icons?.[type ?? ''] !== null || toast.icon),
    )
  }

  /** Whether the loading spinner shows (and, once a promise settles, fades out). */
  get showLoader(): boolean {
    return Boolean(this.toast.promise || (this.type === 'loading' && !this.toast.icon))
  }

  get loaderVisible(): boolean {
    return this.type === 'loading'
  }

  get loaderClass(): string | undefined {
    return cn(this.args.classNames?.loader, this.toast.classNames?.loader)
  }

  get LoadingIcon(): ComponentLike | null | undefined {
    return this.args.icons?.loading
  }

  get Icon(): ComponentLike | null {
    const icons = this.args.icons as Record<string, ComponentLike | null | undefined> | undefined
    return this.toast.icon || icons?.[this.type ?? ''] || iconFor(this.type)
  }

  get titleText(): string | undefined {
    return text(this.toast.title)
  }

  get Title(): ComponentLike | undefined {
    return component(this.toast.title)
  }

  get descriptionText(): string | undefined {
    return text(this.toast.description)
  }

  get Description(): ComponentLike | undefined {
    return component(this.toast.description)
  }

  get descriptionClass(): string | undefined {
    return cn(
      this.args.descriptionClassName,
      this.toast.descriptionClassName,
      this.args.classNames?.description,
      this.toast.classNames?.description,
    )
  }

  get cancel(): ToastAction | undefined {
    return isAction(this.toast.cancel) ? this.toast.cancel : undefined
  }

  get Cancel(): ComponentLike | undefined {
    const cancel = this.toast.cancel
    return cancel && !isAction(cancel) ? cancel : undefined
  }

  get action(): ToastAction | undefined {
    return isAction(this.toast.action) ? this.toast.action : undefined
  }

  get Action(): ComponentLike | undefined {
    const action = this.toast.action
    return action && !isAction(action) ? action : undefined
  }

  get cancelStyle(): ToastStyle | undefined {
    return this.toast.cancelButtonStyle || this.args.cancelButtonStyle
  }

  get actionStyle(): ToastStyle | undefined {
    return this.toast.actionButtonStyle || this.args.actionButtonStyle
  }

  part = (name: keyof ToastClassnames, extra?: string): string | undefined =>
    cn(this.args.classNames?.[name], this.toast.classNames?.[name], extra)

  /** Closes it: it animates out, and its Toaster removes it. */
  deleteToast = (): void => this.chart.remove()

  removing(): void {
    this.offsetBeforeRemove = this.offset
    const id = this.toast.id
    this.args.host.setHeights(heights => heights.filter(height => height.toastId !== id))
    this.timer.sync()
  }

  unmount(): void {
    this.args.host.removeToast(this.toast)
  }

  #dismiss(): void {
    this.deleteToast()
    this.toast.onDismiss?.(this.toast)
  }

  /** Measures it when it is first shown, and starts its entrance. */
  setup = modifier((element: HTMLLIElement) => {
    this.#element = element
    // Once the render is over: the list's modifiers, which set its width, run after its toasts'.
    afterRender(this, () => {
      const height = naturalHeight(element)
      this.initialHeight = height
      const { id, position } = this.toast
      this.args.host.setHeights(heights => [{ toastId: id, height, position }, ...heights])
      // Measuring it laid it out unmounted (below and transparent), so turning `data-mounted`
      // on now is a transition, as sonner's effect after the first paint is.
      this.chart.measured()
    })
  })

  /** Measures it again whenever what it shows changes (sonner's layout effect). */
  remeasure = modifier((element: HTMLLIElement, [mounted]: [boolean, ...unknown[]]) => {
    if (!mounted) return
    afterRender(this, () => {
      const height = naturalHeight(element)
      this.initialHeight = height
      const { id, position } = this.toast
      this.args.host.setHeights(heights =>
        heights.some(each => each.toastId === id)
          ? heights.map(each => (each.toastId === id ? { ...each, height } : each))
          : [{ toastId: id, height, position }, ...heights],
      )
    })
  })

  /** Starts its exit when `toast.dismiss()` marks it deleted. */
  watchDelete = modifier((_element: HTMLLIElement, [deleted]: [boolean | undefined]) => {
    if (!deleted || this.#deleted) return
    this.#deleted = true
    afterRender(this, () => this.#dismiss())
  })

  /**
   * Runs its timer while the stack is collapsed, the pointer isn't on it and the page is
   * showing, and pauses it otherwise (sonner's timer effect). A loading toast, a promise that
   * hasn't settled and `duration: Infinity` have none.
   */
  timerSync = modifier((_element: HTMLLIElement, _: [boolean, ToastT, number]) => this.timer.sync())

  get isUntimed(): boolean {
    return this.type === 'loading' || this.removed
  }

  get isPaused(): boolean {
    return this.paused
  }

  timedOut(): void {
    this.toast.onAutoClose?.(this.toast)
    this.deleteToast()
  }

  get paused(): boolean {
    return this.args.expanded || this.args.interacting || this.args.documentHidden
  }

  onPointerDown = (event: PointerEvent): void => {
    if (event.button === 2) return
    if (this.disabled || !this.dismissible) return
    this.#dragStart = Date.now()
    this.offsetBeforeRemove = this.offset
    const target = event.target as Element
    try {
      // Keeps the pointer's events coming here even once it leaves the toast, as it swipes.
      target.setPointerCapture(event.pointerId)
    } catch {
      // not an active pointer (a synthetic event)
    }
    if (target.tagName === 'BUTTON') return
    this.chart.press()
    this.#pointerStart = { x: event.clientX, y: event.clientY }
  }

  /** The swipe went far or fast enough: the toast goes out the way it went. */
  #swipedOut(horizontal: boolean, amount: number): void {
    this.offsetBeforeRemove = this.offset
    this.toast.onDismiss?.(this.toast)
    const [back, forward] = horizontal ? (['left', 'right'] as const) : (['up', 'down'] as const)
    this.swipeOutDirection = amount > 0 ? forward : back
    this.chart.swipeOut()
  }

  onPointerUp = (): void => {
    if (this.swipeOut || !this.dismissible) return
    this.#pointerStart = null
    const timeTaken = this.#dragStart === null ? NaN : Date.now() - this.#dragStart
    const horizontal = this.#swipeDirection === 'x'
    const style = this.#element?.style
    const swiped = style?.getPropertyValue(`--swipe-amount-${horizontal ? 'x' : 'y'}`)
    const amount = Number(swiped?.replace('px', '') || 0)
    const velocity = Math.abs(amount) / timeTaken

    if (Math.abs(amount) >= SWIPE_THRESHOLD || velocity > 0.11) {
      this.#swipedOut(horizontal, amount)
      return
    }
    style?.setProperty('--swipe-amount-x', '0px')
    style?.setProperty('--swipe-amount-y', '0px')
    this.chart.release()
    this.#swipeDirection = null
  }

  onPointerMove = (event: PointerEvent): void => {
    const start = this.#pointerStart
    if (!start || !this.dismissible) return
    if ((window.getSelection()?.toString().length ?? 0) > 0) return // selecting text
    const yDelta = event.clientY - start.y
    const xDelta = event.clientX - start.x
    this.#swipeDirection ??= directionOf(xDelta, yDelta)
    const directions = this.args.swipeDirections ?? defaultSwipeDirections(this.args.position)
    const allows = (direction: SwipeDirection) => directions.includes(direction)
    let x = 0
    let y = 0
    if (this.#swipeDirection === 'y') y = swipeAmount(yDelta, allows('top'), allows('bottom'))
    else if (this.#swipeDirection === 'x') x = swipeAmount(xDelta, allows('left'), allows('right'))
    if (Math.abs(x) > 0 || Math.abs(y) > 0) this.chart.drag()
    this.#element?.style.setProperty('--swipe-amount-x', `${x}px`)
    this.#element?.style.setProperty('--swipe-amount-y', `${y}px`)
  }

  onDragEnd = (): void => {
    this.chart.dragEnd()
    this.#swipeDirection = null
    this.#pointerStart = null
  }

  onClose = (): void => {
    if (this.disabled || !this.dismissible) return
    this.#dismiss()
  }

  onCancel = (cancel: ToastAction, event: MouseEvent): void => {
    if (!this.dismissible) return
    cancel.onClick?.(event)
    this.deleteToast()
  }

  onAction = (action: ToastAction, event: MouseEvent): void => {
    action.onClick?.(event)
    if (event.defaultPrevented) return
    this.deleteToast()
  }

  <template>
    <li
      tabindex="0"
      class={{this.classes}}
      data-sonner-toast=""
      data-rich-colors={{this.richColors}}
      data-styled={{this.styled}}
      data-mounted={{bool this.mounted}}
      data-promise={{bool this.isPromise}}
      data-swiped={{bool this.isSwiped}}
      data-removed={{bool this.removed}}
      data-visible={{bool this.isVisible}}
      data-y-position={{this.y}}
      data-x-position={{this.x}}
      data-index={{@index}}
      data-front={{bool this.isFront}}
      data-swiping={{bool this.swiping}}
      data-dismissible={{bool this.dismissible}}
      data-type={{this.type}}
      data-invert={{this.invert}}
      data-swipe-out={{bool this.swipeOut}}
      data-swipe-direction={{this.swipeOutDirection}}
      data-expanded={{this.expanded}}
      data-testid={{this.toast.testId}}
      data-test-jn="toast"
      data-test-jn-name="{{this.toast.id}}"
      {{styles this.vars}}
      {{this.setup}}
      {{this.remeasure
        this.mounted
        this.toast.title
        this.toast.description
        this.toast.component
        this.toast.action
        this.toast.cancel
      }}
      {{this.watchDelete this.toast.delete}}
      {{this.timerSync this.paused this.toast this.duration}}
      {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- A drag starts when the pointer goes down. }}
      {{on "pointerdown" this.onPointerDown}}
      {{on "pointerup" this.onPointerUp}}
      {{on "pointermove" this.onPointerMove}}
      {{on "dragend" this.onDragEnd}}
    >
      <ToastCloseButton @item={{this}} />
      <ToastIcon @item={{this}} />
      <ToastText @item={{this}} />
      <ToastCancel @item={{this}} />
      <ToastActionButton @item={{this}} />
    </li>
  </template>
}
