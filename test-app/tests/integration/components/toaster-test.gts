import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, settled, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type { TOC } from '@ember/component/template-only'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { TOASTER_ICONS, TOASTER_STYLE, Toaster, toast, toastsFor } from '@ember-joinery/ember'
import { IconHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { ToastWith } from 'test-app/tests/helpers/harnesses/components/toaster'

/** The colour a token resolves to, as the browser computes a background in it. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.background = `var(${name})`
  getRootElement().append(probe)
  const color = getComputedStyle(probe).backgroundColor
  probe.remove()
  return color
}

/** Waits for an element's CSS transitions (sonner animates its toasts in) to finish. */
async function transitioned(element: Element): Promise<void> {
  await Promise.all(element.getAnimations().map(animation => animation.finished))
}

module('Integration | components | toaster', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  hooks.afterEach(function () {
    document.documentElement.classList.remove('dark')
  })

  test('it renders upstream’s Toaster: its classes, icons and tokens', async function () {
    await render(<template><Toaster /></template>)
    toast.success('Event has been created')
    await settled()
    const toaster = new ToasterHarness()
    const [list] = toaster.lists
    await toaster.classesOf(list!).should.include('toaster')
    await toaster.classesOf(list!).should.include('group')
    for (const [name, value] of Object.entries(TOASTER_STYLE)) {
      // <name> is <value>
      await the(list!.style.getPropertyValue(name)).should.equal(value)
    }
    const item = toaster.find(ToastWith)
    // upstream's cn-toast
    await item.classesOf().should.include('jn-toast')
    await item.classesOf('iconSvg').should.include('lucide')
    await item.classesOf('iconSvg').should.include('jn-toaster-icon')
    await item.classesOf('iconSvg').should.include('jn-size-4')
    // hidden from screen readers
    await new IconHarness({ within: item.icon! }).read('isDecorative').should.be.true()
    // lucide's circle-check
    await item.locate('iconCircle').should.not.be.absent()
    await a11yAudit()
  })

  test('its CSS: a popover’s colours and the theme’s radius, sized and laid out as sonner’s', async function () {
    await render(<template><Toaster /></template>)
    toast('Event has been created', {
      description: 'Sunday, December 03, 2023 at 9:00 AM',
      action: { label: 'Undo', onClick: () => {} },
    })
    await settled()
    const toaster = new ToasterHarness()
    const item = toaster.toast()
    await transitioned(item.element)
    // --normal-bg is --popover
    await item.styleOf('element', 'background-color').should.equal(token('--popover'))
    await item.styleOf('element', 'color').should.equal(token('--popover-foreground'))
    await item.styleOf('element', 'border-top-color').should.equal(token('--border'))
    // sonner's --border-radius: --radius
    await item.styleOf('element', 'border-top-left-radius').should.equal('10px')
    await item.styleOf('element', 'width').should.equal('356px')
    await item.styleOf('element', 'padding-top').should.equal('16px')
    await item.styleOf('element', 'font-size').should.equal('13px')
    await item.styleOf('element', 'display').should.equal('flex')
    // it has come in
    await item.styleOf('element', 'opacity').should.equal('1')
    // sonner's description colour, in light
    await item.styleOf(item.part('description'), 'color').should.equal('rgb(63, 63, 63)')
    await item.styleOf('action', 'height').should.equal('24px')
    // inverted colours
    await item.styleOf('action', 'background-color').should.equal(token('--popover-foreground'))

    const list = toaster.lists[0]!
    const box = await toaster.boxOf(list)
    const viewport = document.documentElement
    await toaster.styleOf(list, 'position').should.equal('fixed')
    // 24px from the right
    await the(viewport.clientWidth - box.right).should.equal(24)
    // and the bottom: the popover's inset is undone
    await the(viewport.clientHeight - box.bottom).should.equal(24)
    await the(box.width).should.equal(356)
    await toaster.styleOf(list, 'border-top-width').should.equal('0px')
    await toaster.styleOf(list, 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await toaster.styleOf(list, 'overflow').should.equal('visible')
    await a11yAudit()
  })

  test('the icons are size-4, and the loading one turns', async function () {
    await render(<template><Toaster /></template>)
    toast.error('Event has not been created')
    toast.loading('Loading...')
    await settled()
    const [loading, error] = new ToasterHarness().findAll(ToastWith)
    await error!.styleOf('iconSvg', 'width').should.equal('16px')
    await error!.styleOf('iconSvg', 'height').should.equal('16px')
    await loading!.classesOf('iconSvg').should.include('jn-toaster-icon-loading')
    await loading!.attributeOf('loader', 'data-visible').should.equal('true')
    // animate-spin
    await loading!.styleOf('iconSvg', 'animation-name').should.not.equal('none')
    await a11yAudit()
  })

  test('its theme follows the page: dark while <html> has .dark, unless @theme says', async function () {
    await render(
      <template>
        <Toaster @name="page" />
        <Toaster @name="light" @id="light" @theme="light" @containerAriaLabel="Light" />
      </template>,
    )
    toast('Page')
    toast('Light', { toasterId: 'light' })
    await settled()
    const page = new ToasterHarness('page')
    await page.read('theme').should.equal('light')

    document.documentElement.classList.add('dark')
    await waitUntil(() => page.theme === 'dark')
    await page.read('theme').should.equal('dark')
    // @theme wins
    await new ToasterHarness('light').read('theme').should.equal('light')
    await a11yAudit()
  })

  test('rich colours colour a toast by its type', async function () {
    await render(<template><Toaster @richColors={{true}} /></template>)
    toast.success('Event has been created')
    await settled()
    const item = new ToasterHarness().toast()
    await transitioned(item.element)
    await item.read('hasRichColors').should.be.true()
    // sonner's --success-bg, hsl(143, 85%, 96%)
    await item.styleOf('element', 'background-color').should.equal('rgb(236, 253, 243)')
    // sonner's success text on its success background is 4.3:1, under AA's 4.5:1 for its 13px
    // text; the guide's Accessibility section says so, and how to change it.
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
  })

  test('@icons, @style and @toastOptions.classNames add to upstream’s', async function () {
    const Star: TOC<object> = <template>
      <span data-test-star>★</span>
    </template>
    const icons = { success: Star }
    const style = { '--width': '320px' }
    const options = { classNames: { toast: 'mine' } }
    await render(
      <template><Toaster @icons={{icons}} @style={{style}} @toastOptions={{options}} /></template>,
    )
    toast.success('Mine')
    toast.error('Upstream’s')
    await settled()
    const toaster = new ToasterHarness()
    const [error, success] = toaster.findAll(ToastWith)
    // the success icon is replaced
    await success!.locate('star').should.not.be.absent()
    // the rest stay
    await error!.classesOf('iconSvg').should.include('jn-toaster-icon')
    await success!.classesOf().should.include('jn-toast')
    await success!.classesOf().should.include('mine')
    const list = toaster.lists[0]!
    await the(list.style.getPropertyValue('--width')).should.equal('320px')
    await the(list.style.getPropertyValue('--normal-bg')).should.equal('var(--popover)')
    // the defaults are exported
    await the(Object.keys(TOASTER_ICONS)).should.have.length(5)
    await a11yAudit()
  })

  test('RTL: sonner’s margins flip where the Toaster is right to left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><Toaster /></DirectionProvider>
      </template>,
    )
    toast('تم إنشاء الحدث', { action: { label: 'تراجع', onClick: () => {} } })
    await settled()
    const toaster = new ToasterHarness()
    await the(toaster.listStates[0]!.dir).should.equal('rtl')
    const box = await toaster.toast().boxOf()
    const action = await toaster.toast().boxOf('action')
    // the action sits at the end of the line, on the left
    await the(action.left - box.left).should.be.below(box.right - action.right)
    await a11yAudit()
  })

  test('toast and toastsFor come from @ember-joinery/ember too', async function () {
    await render(<template><Toaster /></template>)
    toastsFor(this.owner).warning('From the owner')
    await settled()
    await new ToasterHarness().read('titles').should.eql(['From the owner'])
    await new ToasterHarness().toast().read('type').should.equal('warning')
    await a11yAudit()
  })
})
