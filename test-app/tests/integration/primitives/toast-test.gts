import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import type Owner from '@ember/owner'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type { TOC } from '@ember/component/template-only'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { dismissable } from '@ember-joinery/primitives/dismiss'
import { topLayer } from '@ember-joinery/primitives/layer'
import {
  Toaster,
  toast,
  toastOwner,
  toastsFor,
  type CustomToastSignature,
} from '@ember-joinery/primitives/toast'
import {
  ToastHarness,
  ToasterHarness,
  isInTopLayer,
  press,
  pressEscape,
  setupColorScheme,
  setupToaster,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { ToastPartsHarness } from 'test-app/tests/helpers/harnesses/primitives/toast'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

const sleep = (ms: number) => new Promise(resolve => setTimeout(resolve, ms))

module('Integration | primitives | toast', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a toast renders in a live region, with sonner markup and data attributes', async function () {
    await render(<template><Toaster /></template>)
    const toaster = new ToasterHarness()
    await toaster.tagNameOf().should.equal('section')
    await toaster.attributeOf('element', 'aria-label').should.equal('Notifications alt+T')
    await toaster.attributeOf('element', 'aria-live').should.equal('polite')
    await toaster.attributeOf('element', 'aria-relevant').should.equal('additions text')
    await toaster.attributeOf('element', 'aria-atomic').should.equal('false')
    await toaster.attributeOf('element', 'tabindex').should.equal('-1')
    // no list until there is a toast
    await the(toaster.lists.length).should.equal(0)

    const id = toast('Event has been created')
    await settled()

    await the(typeof id).should.equal('number')
    // sonner shows toasts bottom right
    await toaster.read('positions').should.eql(['bottom-right'])
    const [list] = toaster.lists
    await toaster.tagNameOf(list).should.equal('ol')
    await toaster.attributeOf(list!, 'data-sonner-toaster').should.equal('true')
    await toaster.attributeOf(list!, 'data-sonner-theme').should.equal('light')
    await toaster.attributeOf(list!, 'data-y-position').should.equal('bottom')
    await toaster.attributeOf(list!, 'data-x-position').should.equal('right')
    await toaster.attributeOf(list!, 'dir').should.equal('ltr')
    await the(list!.style.getPropertyValue('--width')).should.equal('356px')
    await the(list!.style.getPropertyValue('--gap')).should.equal('14px')
    await the(list!.style.getPropertyValue('--offset-bottom')).should.equal('24px')
    await the(list!.style.getPropertyValue('--mobile-offset-left')).should.equal('16px')

    const item = toaster.toast()
    await item.read('id').should.equal(String(id))
    await item.read('title').should.equal('Event has been created')
    await item.read('description').should.be.null()
    // a plain toast has no type
    await item.read('type').should.be.null()
    await item.read('position').should.equal('bottom-right')
    // it has come in
    await item.read('isMounted').should.be.true()
    await item.read('isFront').should.be.true()
    await item.read('isVisible').should.be.true()
    await item.read('isStyled').should.be.true()
    await item.read('isDismissible').should.be.true()
    await item.read('isExpanded').should.be.false()
    // a plain toast has no icon
    await item.read('icon').should.be.null()
    await item.tagNameOf().should.equal('li')
    await item.attributeOf('element', 'data-sonner-toast').should.equal('')
    await item.attributeOf('element', 'tabindex').should.equal('0')
    await item.attributeOf('element', 'data-index').should.equal('0')
    // unset, as sonner leaves it
    await item.attributeOf('element', 'data-rich-colors').should.be.null()
    await the(item.element.style.getPropertyValue('--z-index')).should.equal('1')
    await a11yAudit()
  })

  test('the list is in the top layer, and counts as inside every dismissable layer', async function () {
    class State {
      @tracked open = true
    }
    const state = new State()
    const close = () => (state.open = false)
    await render(
      <template>
        {{#if state.open}}
          <div {{topLayer}} {{dismissable onDismiss=close}} data-test-layer>A popover</div>
        {{/if}}
        <Toaster />
      </template>,
    )
    toast('Saved', { action: { label: 'Undo', onClick: () => {} } })
    await settled()
    const toaster = new ToasterHarness()
    // above everything, dialogs included
    await the(isInTopLayer(toaster.lists[0])).should.be.true()

    await press(toaster.toast().element)
    // pressing a toast closes no layer
    await the(state.open).should.be.true()
    await a11yAudit()
  })

  test('each type has its own icon; loading has the spinner', async function () {
    await render(<template><Toaster /></template>)
    toast.success('Event has been created')
    toast.info('Be at the area 10 minutes before the event time')
    toast.warning('Event start time cannot be earlier than 8am')
    toast.error('Event has not been created')
    toast.loading('Loading...')
    toast.message('A message')
    await settled()

    const toaster = new ToasterHarness()
    // newest first
    await the(toaster.toasts.map(each => each.type)).should.eql([
      null,
      'loading',
      'error',
      'warning',
      'info',
      'success',
    ])
    for (const each of toaster.findAll(ToastPartsHarness).slice(2)) {
      // each type has sonner's icon
      await each.locate('iconSvg').should.not.be.absent()
    }
    const loading = toaster.find(ToastPartsHarness, { index: 1 })
    await loading.read('isLoading').should.be.true()
    await loading.attributeOf('loadingWrapper', 'data-visible').should.equal('true')
    await loading.read('loadingBars').should.have.length(12)
    await a11yAudit()
  })

  test('a description, an action and a cancel button', async function () {
    const calls: string[] = []
    await render(<template><Toaster /></template>)
    toast('Event has been created', {
      description: 'Sunday, December 03, 2023 at 9:00 AM',
      action: { label: 'Undo', onClick: () => calls.push('undo') },
      cancel: { label: 'Cancel', onClick: () => calls.push('cancel') },
    })
    await settled()

    const item = new ToasterHarness().toast()
    await item.read('description').should.equal('Sunday, December 03, 2023 at 9:00 AM')
    await item.textOf('action').should.equal('Undo')
    await item.attributeOf('action', 'data-button').should.equal('true')
    await item.attributeOf('action', 'data-action').should.equal('true')
    await item.textOf('cancel').should.equal('Cancel')
    await item.attributeOf('cancel', 'data-cancel').should.equal('true')
    await a11yAudit()

    await item.clickAction()
    await the(calls).should.eql(['undo'])
    // the action closed it
    await item.read('exists').should.be.false()

    toast('Again', { cancel: { label: 'Cancel', onClick: () => calls.push('cancel') } })
    await settled()
    await new ToasterHarness().toast().clickCancel()
    await the(calls).should.eql(['undo', 'cancel'])
    // the cancel button closed it
    await new ToasterHarness().read('count').should.equal(0)
  })

  test("an action that prevents the event's default keeps the toast", async function () {
    await render(<template><Toaster /></template>)
    toast('Kept', { action: { label: 'Keep', onClick: event => event.preventDefault() } })
    await settled()
    const item = new ToasterHarness().toast()
    await item.clickAction()
    await item.read('exists').should.be.true()
    await item.read('isRemoved').should.be.false()
    await a11yAudit()
  })

  test('the close button, from the Toaster or the toast, closes it and calls onDismiss', async function () {
    const dismissed: string[] = []
    await render(<template><Toaster @closeButton={{true}} /></template>)
    toast('Closable', { onDismiss: t => dismissed.push(String(t.title)) })
    toast('Not closable', { closeButton: false })
    await settled()
    const toaster = new ToasterHarness()
    const [without, closable] = toaster.toasts
    // the toast's closeButton wins
    await the(without!.closeButton).should.be.null()
    await closable!.attributeOf('closeButton', 'aria-label').should.equal('Close toast')
    await closable!.attributeOf('closeButton', 'data-close-button').should.equal('true')
    await a11yAudit()

    await closable!.close()
    await the(dismissed).should.eql(['Closable'])
    await toaster.read('titles').should.eql(['Not closable'])
  })

  test('toast.dismiss() closes one toast, or all of them', async function () {
    const dismissed: unknown[] = []
    await render(<template><Toaster /></template>)
    const first = toast('First', { onDismiss: t => dismissed.push(t.id) })
    toast('Second')
    toast('Third')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('count').should.equal(3)

    toast.dismiss(first)
    await settled()
    // onDismiss ran
    await the(dismissed).should.eql([first])
    await toaster.read('titles').should.eql(['Third', 'Second'])
    // getToasts leaves out the dismissed
    await the(toast.getToasts().map(t => t.title)).should.eql(['Second', 'Third'])
    await the(toast.getHistory().length).should.equal(3)

    toast.dismiss()
    await settled()
    await toaster.read('count').should.equal(0)
    // the list goes with the last toast
    await the(toaster.lists.length).should.equal(0)
    await a11yAudit()
  })

  test('a toast with the same id updates in place', async function () {
    await render(<template><Toaster /></template>)
    toast.loading('Uploading…', { id: 'upload' })
    await settled()
    const item = new ToastHarness('upload')
    await item.read('isLoading').should.be.true()

    toast.success('Uploaded', { id: 'upload' })
    await settled()
    await new ToasterHarness().read('count').should.equal(1)
    await item.read('title').should.equal('Uploaded')
    await item.read('type').should.equal('success')
    await a11yAudit()
  })

  test('toast.promise() shows loading, then success from the result', async function () {
    let resolve!: (value: { name: string }) => void
    const finished: string[] = []
    await render(<template><Toaster /></template>)
    const result = toast.promise(new Promise<{ name: string }>(r => (resolve = r)), {
      loading: 'Loading...',
      success: data => `${data.name} has been created`,
      error: 'Error',
      finally: () => void finished.push('finally'),
    })
    await settled()
    const toaster = new ToasterHarness()
    const item = toaster.toast()
    await item.read('isLoading').should.be.true()
    await item.read('isPromise').should.be.true()
    await item.read('title').should.equal('Loading...')
    await item.read('id').should.equal(String(result.id))

    resolve({ name: 'Event' })
    await waitUntil(() => item.type === 'success')
    await item.read('title').should.equal('Event has been created')
    await the(await result.unwrap()).should.eql({ name: 'Event' })
    await the(finished).should.eql(['finally'])
    // the outcome replaced the loading toast
    await toaster.read('count').should.equal(1)
    await a11yAudit()
  })

  test('toast.promise() shows the error, for a rejection, an Error or a failed Response', async function (assert) {
    await render(<template><Toaster /></template>)
    const rejected = toast.promise(Promise.reject(new Error('nope')), {
      loading: 'Loading...',
      error: (error: unknown) => `Failed: ${(error as Error).message}`,
    })
    toast.promise(Promise.resolve(new Error('as a value')), { loading: 'Two', error: 'Error' })
    toast.promise(Promise.resolve({ ok: false, status: 500 }), {
      loading: 'Three',
      error: (message: unknown) => String(message),
      description: 'It failed',
    })
    await assert.rejects(rejected.unwrap(), /nope/)
    const toaster = new ToasterHarness()
    await waitUntil(() => toaster.toasts.every(each => each.type === 'error'))
    await toaster.read('titles').should.eql(['HTTP error! status: 500', 'Error', 'Failed: nope'])
    await the(toaster.toast().description).should.equal('It failed')
    await a11yAudit()
  })

  test('toast.dismiss() takes what toast.promise() returns, and closes nothing for a non-id', async function () {
    await render(<template><Toaster /></template>)
    const pending = toast.promise(new Promise(() => {}), { loading: 'Waiting' })
    toast('Stays')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('count').should.equal(2)

    // sonner code that keeps toast.promise()'s result as the id.
    const id = toast.dismiss(pending)
    await settled()
    await the(id).should.equal(pending.id)
    // the promise toast closed
    await toaster.read('titles').should.eql(['Stays'])

    // Not an id: it closes nothing (not every toast, as no id would), and Ember's debug build
    // warns (joinery.toast.dismiss-id). The test app runs Ember's production build, without it.
    toast.dismiss({ id: 1 } as never)
    await settled()
    // a value that is not an id closes nothing
    await toaster.read('titles').should.eql(['Stays'])
    await a11yAudit()
  })

  test('a promise toast dismissed while it waits stays dismissed when the promise settles', async function () {
    let resolve!: (value: string) => void
    await render(<template><Toaster /></template>)
    const result = toast.promise(new Promise<string>(r => (resolve = r)), {
      loading: 'Saving',
      success: 'Saved',
    })
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('count').should.equal(1)

    toast.dismiss(result)
    await settled()
    await toaster.read('count').should.equal(0)

    resolve('done')
    await result.unwrap()
    await settled()
    // the outcome does not bring it back
    await toaster.read('count').should.equal(0)
    // nor lists it as shown
    await the(toast.getToasts().some(each => each.id === result.id)).should.be.false()
    await a11yAudit()
  })

  test('a promise with nothing to show for its outcome takes the loading toast away', async function () {
    await render(<template><Toaster /></template>)
    toast.promise(Promise.resolve('done'), { loading: 'Working' })
    const toaster = new ToasterHarness()
    await waitUntil(() => toaster.count === 0 && toaster.lists.length === 0)
    await toaster.read('count').should.equal(0)
    await a11yAudit()
  })

  test('the stack: newest in front, three visible, collapsed until hovered', async function () {
    await render(<template><Toaster /></template>)
    for (const title of ['One', 'Two', 'Three', 'Four']) toast(title)
    await settled()
    const toaster = new ToasterHarness()
    const [front, second, third, fourth] = toaster.toasts
    await toaster.read('titles').should.eql(['Four', 'Three', 'Two', 'One'])
    await the(front!.isFront).should.be.true()
    await the(second!.isFront).should.be.false()
    await the(third!.isVisible).should.be.true()
    // only three show
    await the(fourth!.isVisible).should.be.false()
    await the(front!.element.style.getPropertyValue('--z-index')).should.equal('4')
    await the(fourth!.element.style.getPropertyValue('--z-index')).should.equal('1')
    await toaster.read('isExpanded').should.be.false()
    await the(toaster.lists[0]!.style.getPropertyValue('--front-toast-height')).should.equal(
      getComputedStyle(front!.element).height,
    )
    // sonner's CSS animates the height; read it once that is done.
    await Promise.all(second!.element.getAnimations().map(animation => animation.finished))
    // a collapsed toast takes the front one’s height
    await the(getComputedStyle(second!.element).height).should.equal(
      getComputedStyle(front!.element).height,
    )
    const offset = (item: ToastHarness) =>
      Number.parseFloat(item.element.style.getPropertyValue('--offset'))
    await the(offset(front!)).should.equal(0)
    const height = front!.element.getBoundingClientRect().height
    // below the front one, one gap apart
    await the(offset(second!)).should.equal(height + 14)

    await toaster.hover()
    // hovering expands it
    await toaster.read('isExpanded').should.be.true()
    await toaster.unhover()
    await toaster.read('isExpanded').should.be.false()
    await a11yAudit()
  })

  test('@expand shows the stack expanded, and @visibleToasts how many show', async function () {
    await render(<template><Toaster @expand={{true}} @visibleToasts={{2}} @gap={{8}} /></template>)
    toast('One')
    toast('Two')
    toast('Three')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('isExpanded').should.be.true()
    await the(toaster.toasts.map(each => each.isVisible)).should.eql([true, true, false])
    await the(toaster.lists[0]!.style.getPropertyValue('--gap')).should.equal('8px')
    await the(toaster.toast().element.style.getPropertyValue('--initial-height')).should.equal(
      'auto',
    )
    await a11yAudit()
  })

  test('a toast closes itself after its duration, unless hovered', async function () {
    const closed: unknown[] = []
    await render(<template><Toaster @duration={{150}} /></template>)
    toast('Short', { onAutoClose: t => closed.push(t.title) })
    toast('Forever', { duration: Infinity })
    await settled()
    const toaster = new ToasterHarness()
    await toaster.hover()
    await sleep(300)
    // hovering pauses the timers
    await toaster.read('count').should.equal(2)

    await toaster.unhover()
    await waitUntil(() => toaster.count === 1, { timeout: 2000 })
    await settled()
    await the(closed).should.eql(['Short'])
    // duration: Infinity stays
    await toaster.read('titles').should.eql(['Forever'])
    await a11yAudit()
  })

  test('a paused toast keeps only the time it had left', async function () {
    await render(<template><Toaster @duration={{1000}} /></template>)
    toast('Half gone')
    await settled()
    const toaster = new ToasterHarness()
    await sleep(700)
    await toaster.hover()
    await toaster.unhover()
    await toaster.read('count').should.equal(1)
    // About 300ms were left; a fresh 1000ms would outlast the wait.
    await waitUntil(() => toaster.count === 0, { timeout: 600 })
    await toaster.read('count').should.equal(0)
    await a11yAudit()
  })

  test('a loading toast has no timer', async function () {
    await render(<template><Toaster @duration={{50}} /></template>)
    toast.loading('Loading...')
    await sleep(200)
    await new ToasterHarness().read('count').should.equal(1)
    await a11yAudit()
  })

  test('swiping a toast towards its side dismisses it; a short slow swipe springs back', async function () {
    const dismissed: unknown[] = []
    await render(<template><Toaster /></template>)
    toast('Swipe me', { onDismiss: t => dismissed.push(t.title) })
    await settled()
    const toaster = new ToasterHarness()
    const item = toaster.toast()

    await item.swipe('right', { distance: 20, duration: 400 })
    // too short and too slow
    await item.read('exists').should.be.true()
    await item.read('isRemoved').should.be.false()
    // back in place
    await the(item.element.style.getPropertyValue('--swipe-amount-x')).should.equal('0px')

    await item.swipe('right')
    await the(dismissed).should.eql(['Swipe me'])
    await toaster.read('count').should.equal(0)
    await a11yAudit()
  })

  test('a swipe away from its sides is dampened; a toast that is not dismissible stays', async function () {
    await render(<template><Toaster /></template>)
    toast('Stays', { dismissible: false })
    await settled()
    const item = new ToasterHarness().toast()
    await item.read('isDismissible').should.be.false()
    await item.swipe('right')
    // not dismissible
    await item.read('exists').should.be.true()

    toast.dismiss(item.id)
    toast('Bottom right')
    await settled()
    const other = new ToasterHarness().find(ToastPartsHarness)
    const element = other.element
    await other.sendPointer('pointerdown', {
      clientX: 100,
      clientY: 100,
      button: 0,
      pointerId: 1,
    })
    await other.sendPointer('pointermove', { clientX: 100, clientY: 40, pointerId: 1 })
    await other.sendPointer('pointermove', { clientX: 100, clientY: 20, pointerId: 1 })
    const amount = Number.parseFloat(element.style.getPropertyValue('--swipe-amount-y'))
    // up, against its sides, follows less
    await the(amount < 0 && amount > -80).should.be.true()
    await other.attributeOf('element', 'data-swiping').should.equal('true')
    await other.sendPointer('pointerup', { pointerId: 1 })
    await a11yAudit()
  })

  test('the hotkey expands the stack and focuses it; Escape collapses it', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <Toaster />
      </template>,
    )
    toast('One')
    toast('Two')
    await settled()
    const toaster = new ToasterHarness()
    await fixture('before').locate().focus()

    await toaster.pressHotkey()
    await toaster.read('isExpanded').should.be.true()
    await toaster.isFocusedAt(toaster.lists[0]!).should.be.true()

    await pressEscape()
    await toaster.read('isExpanded').should.be.false()
    await a11yAudit()
  })

  test('a custom @hotkey and @containerAriaLabel name the region', async function () {
    const keys = ['metaKey', 'KeyJ']
    await render(<template><Toaster @hotkey={{keys}} @containerAriaLabel="Alerts" /></template>)
    toast('One')
    toast('Two')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('label').should.equal('Alerts meta+J')
    await toaster.pressHotkey()
    // Alt+T does nothing
    await toaster.read('isExpanded').should.be.false()
    await toaster.pressHotkey(keys)
    await toaster.read('isExpanded').should.be.true()
    await a11yAudit()
  })

  test('focus in a toast expands the stack and pauses it; leaving gives focus back', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <Toaster @duration={{150}} />
      </template>,
    )
    toast('One')
    toast('Two')
    await settled()
    const toaster = new ToasterHarness()
    await fixture('before').locate().focus()
    await toaster.toast().focus()
    // a keyboard user sees the whole stack
    await toaster.read('isExpanded').should.be.true()
    await sleep(300)
    // and the timers wait
    await toaster.read('count').should.equal(2)

    await toaster.toast({ index: 1 }).locate().focus()
    // moving between toasts keeps it
    await toaster.read('isExpanded').should.be.true()

    const outside = document.createElement('button')
    getRootElement().append(outside)
    await toaster.locate(outside).focus()
    // focus goes back where it was
    await fixture('before').isFocusedAt().should.be.true()
    await toaster.read('isExpanded').should.be.false()
    outside.remove()
    await a11yAudit()
  })

  test('keyboard focus holds the stack open when the pointer leaves', async function () {
    await render(<template><Toaster /></template>)
    toast('One')
    toast('Two')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.hover()
    await toaster.toast().focus()
    await toaster.unhover()
    // a keyboard user still sees the whole stack
    await toaster.read('isExpanded').should.be.true()
    await a11yAudit()
  })

  test('a press focuses a toast but holds nothing: the pointer leaving collapses it, as in sonner', async function () {
    await render(<template><Toaster @duration={{150}} /></template>)
    toast('One')
    toast('Two')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.hover()
    await press(toaster.toast().element)
    // pressing the toast focused it
    await toaster.toast().isFocusedAt().should.be.true()
    // still expanded under the pointer
    await toaster.read('isExpanded').should.be.true()

    await toaster.unhover()
    // the pointer leaving collapses it, focus or not
    await toaster.read('isExpanded').should.be.false()
    await waitUntil(() => toaster.count === 0, { timeout: 2000 })
    // and the timers ran again
    await toaster.read('count').should.equal(0)
    await a11yAudit()
  })

  test('positions: the Toaster’s, and a list for each position a toast asks for', async function () {
    await render(<template><Toaster @position="top-center" /></template>)
    toast('Default')
    toast('Top left', { position: 'top-left' })
    toast('Bottom right', { position: 'bottom-right' })
    await settled()
    const toaster = new ToasterHarness()
    // its own first, then the toasts', newest first
    await toaster.read('positions').should.eql(['top-center', 'bottom-right', 'top-left'])
    await the(toaster.toasts.map(each => `${each.title}: ${each.position}`)).should.eql([
      'Default: top-center',
      'Bottom right: bottom-right',
      'Top left: top-left',
    ])
    const [topCenter] = toaster.lists
    await toaster.attributeOf(topCenter!, 'data-y-position').should.equal('top')
    await toaster.attributeOf(topCenter!, 'data-x-position').should.equal('center')
    await the(getComputedStyle(topCenter!).position).should.equal('fixed')
    // sonner's offset from the top
    await the(getComputedStyle(topCenter!).top).should.equal('24px')
    await a11yAudit()
  })

  test('@offset and @mobileOffset, as one length or per side', async function () {
    const offset = { top: 10, left: '2rem' }
    await render(<template><Toaster @offset={{offset}} @mobileOffset={{8}} /></template>)
    toast('Offset')
    await settled()
    const [list] = new ToasterHarness().lists
    await the(list!.style.getPropertyValue('--offset-top')).should.equal('10px')
    await the(list!.style.getPropertyValue('--offset-left')).should.equal('2rem')
    // the rest default
    await the(list!.style.getPropertyValue('--offset-bottom')).should.equal('24px')
    await the(list!.style.getPropertyValue('--mobile-offset-right')).should.equal('8px')
    await a11yAudit()
  })

  test('@theme: light by default, or dark', async function () {
    class State {
      @tracked theme: 'light' | 'dark' | undefined
    }
    const state = new State()
    await render(<template><Toaster @theme={{state.theme}} /></template>)
    toast('Themed')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('theme').should.equal('light')
    state.theme = 'dark'
    await settled()
    await toaster.read('theme').should.equal('dark')
    await a11yAudit()
  })

  test('richColors, invert and unstyled', async function () {
    await render(<template><Toaster @richColors={{true}} @invert={{true}} /></template>)
    toast.success('Rich')
    toast('Plain', { richColors: false, unstyled: true })
    await settled()
    const [plain, rich] = new ToasterHarness().toasts
    await the(rich!.hasRichColors).should.be.true()
    await the(rich!.isInverted).should.be.true()
    // the toast's own setting wins
    await the(plain!.hasRichColors).should.be.false()
    await the(plain!.isStyled).should.be.false()
    await a11yAudit()
  })

  test('classNames, className and styles go on the parts', async function () {
    const options = {
      className: 'from-options',
      classNames: { toast: 'my-toast', title: 'my-title', success: 'my-success' },
      style: { '--my-var': '1' },
    }
    const style = { '--normal-border': 'blue' }
    await render(
      <template><Toaster @toastOptions={{options}} @style={{style}} class="my-list" /></template>,
    )
    toast.success('Styled', {
      className: 'own',
      descriptionClassName: 'own-description',
      description: 'With a description',
      style: { marginTop: '2px' },
    })
    await settled()
    const toaster = new ToasterHarness()
    const item = toaster.toast()
    await item.classesOf().should.include('from-options')
    await item.classesOf().should.include('own')
    await item.classesOf().should.include('my-toast')
    await item.classesOf().should.include('my-success')
    await item.classesOf(item.part('title')).should.include('my-title')
    await item.classesOf(item.part('description')).should.include('own-description')
    await the(item.element.style.getPropertyValue('--my-var')).should.equal('1')
    // camelCase works
    await the(item.element.style.getPropertyValue('margin-top')).should.equal('2px')
    // attributes go on each list
    await toaster.classesOf(toaster.lists[0]!).should.include('my-list')
    await the(toaster.lists[0]!.style.getPropertyValue('--normal-border')).should.equal('blue')
    await a11yAudit()
  })

  test('a component as the title, description, icon or action, and a custom toast', async function () {
    const Title: TOC<object> = <template>
      <strong data-test-title>Bold</strong>
    </template>
    const Icon: TOC<object> = <template>
      <span data-test-icon>★</span>
    </template>
    const Action: TOC<object> = <template>
      <button type="button" data-test-action>Mine</button>
    </template>
    const Custom: TOC<CustomToastSignature> = <template>
      <div data-test-custom>Custom
        {{@id}}
        <button type="button" data-test-dismiss {{on "click" @dismiss}}>Dismiss</button></div>
    </template>
    await render(<template><Toaster /></template>)
    toast(Title, { description: Title, icon: Icon, action: Action })
    toast.custom(Custom, { id: 'custom' })
    await settled()

    const toaster = new ToasterHarness()
    const custom = new ToastPartsHarness('custom')
    // a custom toast is unstyled
    await custom.read('isStyled').should.be.false()
    await custom.textOf('customBody').should.equal('Custom custom Dismiss')

    const item = toaster.find(ToastPartsHarness, { index: 1 })
    await item.locate('titleComponent').should.not.be.absent()
    await item.locate('descriptionComponent').should.not.be.absent()
    await item.locate('iconComponent').should.not.be.absent()
    await item.locate('actionComponent').should.not.be.absent()
    await a11yAudit()

    await custom.locate('dismissButton').click()
    // @dismiss closes it
    await custom.read('exists').should.be.false()
  })

  test('@icons replace the types’ icons; null hides one', async function () {
    const Mine: TOC<object> = <template>
      <span data-test-mine>!</span>
    </template>
    const icons = { success: Mine, error: null }
    await render(<template><Toaster @icons={{icons}} /></template>)
    toast.success('Mine')
    toast.error('None')
    await settled()
    const [none, mine] = new ToasterHarness().findAll(ToastPartsHarness)
    await mine!.locate('customIcon').should.not.be.absent()
    await the(none!.icon).should.be.null()
    await a11yAudit()
  })

  test('@id: a Toaster shows only the toasts for it', async function () {
    await render(
      <template>
        <Toaster @name="main" />
        {{! Two regions on a page need two names. }}
        <Toaster @name="side" @id="side" @position="top-left" @containerAriaLabel="Side" />
      </template>,
    )
    toast('Main')
    toast('Side', { toasterId: 'side' })
    await settled()
    await new ToasterHarness('main').read('titles').should.eql(['Main'])
    await new ToasterHarness('side').read('titles').should.eql(['Side'])
    await a11yAudit()
  })

  test('RTL: the lists take the direction where the Toaster is, or @dir', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><Toaster @name="inside" /></DirectionProvider>
        <Toaster @name="explicit" @id="explicit" @dir="rtl" @containerAriaLabel="Explicit" />
      </template>,
    )
    toast('مرحبا')
    toast('Explicit', { toasterId: 'explicit' })
    await settled()
    await the(new ToasterHarness('inside').listStates[0]!.dir).should.equal('rtl')
    await the(new ToasterHarness('explicit').listStates[0]!.dir).should.equal('rtl')
    const item = new ToasterHarness('inside').toast()
    // sonner's right-to-left margins
    await the(
      getComputedStyle(item.element).getPropertyValue('--toast-button-margin-end').trim(),
    ).should.equal('auto')
    await a11yAudit()
  })

  test('toasts belong to the owner: toastsFor(), and toast() before a Toaster renders', async function () {
    // setupToaster points toast() at the test
    await the(toastOwner()).should.equal(this.owner)
    toast('Made early')
    // Read both now: each await below lets the microtask run.
    const atOnce = toast.getToasts().map(t => t.title)
    const forTheToasters = [...toastsFor(this.owner).toasts]
    // getToasts() has it at once
    await the(atOnce).should.eql(['Made early'])
    // the Toasters get it a microtask later
    await the(forTheToasters).should.eql([])
    await settled()
    await the(toastsFor(this.owner).toasts.map(t => t.title)).should.eql(['Made early'])
    await render(<template><Toaster /></template>)
    // it shows once a Toaster renders
    await new ToasterHarness().read('titles').should.eql(['Made early'])
    toastsFor(this.owner).info('From the owner')
    await settled()
    await new ToasterHarness().read('titles').should.eql(['From the owner', 'Made early'])
    await a11yAudit()
  })

  test('toast() can be called while rendering, after the Toaster has read its toasts', async function () {
    // As upstream's manual install puts <Toaster /> before the page: the Toaster renders first,
    // then a component further down makes a toast as it is created.
    class Welcome extends Component {
      constructor(owner: Owner, args: object) {
        super(owner, args)
        toast('Welcome back')
      }
      get greeting() {
        toast.info('From a getter')
        return 'Hello'
      }
      <template>
        <p>{{this.greeting}}</p>
      </template>
    }
    await render(
      <template>
        <Toaster />
        <Welcome />
      </template>,
    )
    await new ToasterHarness().read('titles').should.eql(['From a getter', 'Welcome back'])
    await a11yAudit()
  })

  test('a button can make a toast in a template, with fn', async function () {
    await render(
      <template>
        <button type="button" data-test-make {{on "click" (fn toast "Clicked" undefined)}}>
          Toast
        </button>
        <Toaster />
      </template>,
    )
    await fixture('make').locate().click()
    await new ToasterHarness().read('titles').should.eql(['Clicked'])
    await a11yAudit()
  })
})

module('Integration | primitives | toast, without setupToaster', function (hooks) {
  setupRenderingTest(hooks)

  test('a rendered Toaster binds toast() to its owner, until it goes', async function () {
    class State {
      @tracked shown = true
    }
    const state = new State()
    await render(<template>{{#if state.shown}}<Toaster />{{/if}}</template>)
    await the(toastOwner()).should.equal(this.owner)
    toast('Hello')
    await settled()
    await new ToasterHarness().read('titles').should.eql(['Hello'])
    state.shown = false
    await settled()
    // no Toaster, no owner
    await the(toastOwner()).should.be.undefined()
    await a11yAudit()
  })

  test('the previous test’s toasts are gone', async function () {
    await render(<template><Toaster /></template>)
    // each owner starts with none
    await the(toastsFor(this.owner).toasts).should.eql([])
    await new ToasterHarness().read('count').should.equal(0)
    await a11yAudit()
  })
})

module('Integration | primitives | toast, system theme', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)
  const scheme = setupColorScheme(hooks, { system: 'dark' })

  test('@theme="system" follows the system, and its changes', async function () {
    await render(<template><Toaster @theme="system" /></template>)
    toast('Themed')
    await settled()
    const toaster = new ToasterHarness()
    await toaster.read('theme').should.equal('dark')
    scheme.setSystem('light')
    await settled()
    await toaster.read('theme').should.equal('light')
    await a11yAudit()
  })
})
