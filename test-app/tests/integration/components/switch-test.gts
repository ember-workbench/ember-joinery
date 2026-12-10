import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Moon, Sun } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Icon, Switch, type SwitchSize } from '@ember-joinery/ember'
import { IconHarness, SwitchHarness, pressKey, tab, the } from '@ember-joinery/test-support'

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

/**
 * How far the thumb has slid from the inline start of its track, once its slide
 * (`transition-transform`) has finished: positive to the right, negative to the left.
 */
function offsetOf(thumb: HTMLElement): number {
  for (const animation of thumb.getAnimations()) animation.finish()
  const track = thumb.parentElement!
  const box = track.getBoundingClientRect()
  const border = Number.parseFloat(getComputedStyle(track).borderLeftWidth)
  const rect = thumb.getBoundingClientRect()
  // The test runner shows its container scaled down; the rects are in the page's pixels.
  const scale = box.width / track.offsetWidth
  const offset =
    getComputedStyle(track).direction === 'rtl'
      ? rect.right - (box.right - border * scale)
      : rect.left - (box.left + border * scale)
  return Math.round(offset / scale)
}

/** Whether a radius is `rounded-full`'s, which the browser clamps to some huge length. */
const isFull = (radius: string) => Number.parseFloat(radius) > 1000

const SIZES: SwitchSize[] = ['default', 'sm']

module('Integration | components | switch', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's classes, slots and size", async function () {
    await render(
      <template>
        <Switch @name="airplane" id="airplane-mode" />
        <label for="airplane-mode">Airplane Mode</label>
        {{#each SIZES as |size|}}
          <Switch @name={{size}} @size={{size}} aria-label={{size}} />
        {{/each}}
      </template>,
    )
    const airplane = new SwitchHarness('airplane')
    await airplane.tagNameOf().should.equal('button')
    await airplane.classesOf().should.include('jn-switch')
    await airplane.classesOf().should.include('peer')
    await airplane.classesOf().should.include('group/switch')
    await airplane.attributeOf('element', 'data-slot').should.equal('switch')
    await airplane.attributeOf('element', 'data-size').should.equal('default')
    await airplane.attributeOf('element', 'role').should.equal('switch')
    await airplane.attributeOf('element', 'data-state').should.equal('unchecked')
    await airplane.classesOf('thumb').should.include('jn-switch-thumb')
    await airplane.attributeOf('thumb', 'data-slot').should.equal('switch-thumb')
    await airplane.attributeOf('thumb', 'data-state').should.equal('unchecked')
    await airplane.read('label').should.equal('Airplane Mode')
    for (const size of SIZES) await new SwitchHarness(size).read('size').should.equal(size)
    await a11yAudit()
  })

  test('its style sheet sizes it, colours it and slides the thumb, without Tailwind', async function () {
    await render(
      <template>
        <Switch @name="default" aria-label="Default" />
        <Switch @name="sm" @size="sm" aria-label="Small" />
        <Switch @name="on" @defaultChecked={{true}} aria-label="On" />
        <Switch @name="disabled" @disabled={{true}} aria-label="Disabled" />
      </template>,
    )
    const harness = (name: string) => new SwitchHarness(name)
    const style = (name: string) => getComputedStyle(harness(name).element)
    // data-[size=default]:w-[32px]
    await harness('default').styleOf('element', 'width').should.equal('32px')
    // data-[size=default]:h-[18.4px]
    await the(Math.round(Number.parseFloat(style('default').height) * 10) / 10).should.equal(18.4)
    // rounded-full
    await the(isFull(style('default').borderTopLeftRadius)).should.be.true()
    await harness('default').styleOf('element', 'display').should.equal('inline-flex')
    await harness('default')
      .styleOf('element', 'background-color')
      .should.equal(resolved('var(--input)'))
    await harness('sm').styleOf('element', 'width').should.equal('24px')
    await harness('sm').styleOf('element', 'height').should.equal('14px')
    await harness('on')
      .styleOf('element', 'background-color')
      .should.equal(resolved('var(--primary)'))
    // data-disabled:opacity-50
    await harness('disabled').styleOf('element', 'opacity').should.equal('0.5')
    await harness('disabled').styleOf('element', 'cursor').should.equal('not-allowed')

    // size-4 in a default switch
    await harness('default').styleOf('thumb', 'width').should.equal('16px')
    // size-3 in a small one
    await harness('sm').styleOf('thumb', 'width').should.equal('12px')
    await harness('default')
      .styleOf('thumb', 'background-color')
      .should.equal(resolved('var(--background)'))
    await harness('default').styleOf('thumb', 'pointer-events').should.equal('none')
    // unchecked, at the start
    await the(offsetOf(harness('default').thumb!)).should.equal(0)
    // checked: 100% - 2px along
    await the(offsetOf(harness('on').thumb!)).should.equal(14)

    await harness('sm').toggle()
    // a small one slides less
    await the(offsetOf(harness('sm').thumb!)).should.equal(10)
    await a11yAudit()
  })

  test('RTL: the thumb slides the other way', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Switch @name="rtl" @defaultChecked={{true}} aria-label="المشاركة عبر الأجهزة" />
          <Switch @name="rtl-sm" @size="sm" aria-label="صغير" />
        </DirectionProvider>
      </template>,
    )
    const rtl = new SwitchHarness('rtl')
    // checked, it moves left
    await the(offsetOf(rtl.thumb!)).should.equal(-14)
    const box = rtl.element.getBoundingClientRect()
    const thumb = rtl.thumb!.getBoundingClientRect()
    // to the left end
    await the(thumb.left - box.left < 3).should.be.true()

    const small = new SwitchHarness('rtl-sm')
    const start = small.thumb!.getBoundingClientRect()
    const end = small.element.getBoundingClientRect()
    // unchecked, it sits at the right, the inline start
    await the(end.right - start.right < 3).should.be.true()
    await small.toggle()
    await the(offsetOf(small.thumb!)).should.equal(-10)
    await a11yAudit()
  })

  test('controlled and uncontrolled', async function () {
    class State {
      @tracked on = false
    }
    const state = new State()
    const change = (checked: boolean) => (state.on = checked)
    await render(
      <template>
        <Switch @name="mine" @defaultChecked={{true}} aria-label="Mine" />
        <Switch
          @name="theirs"
          @checked={{state.on}}
          @onCheckedChange={{change}}
          aria-label="Theirs"
        />
      </template>,
    )
    const mine = new SwitchHarness('mine')
    await mine.toggle()
    await mine.read('isChecked').should.be.false()
    const theirs = new SwitchHarness('theirs')
    await theirs.toggle()
    await the(state.on).should.be.true()
    await theirs.read('isChecked').should.be.true()
    state.on = false
    await settled()
    await theirs.read('isChecked').should.be.false()
    await a11yAudit()
  })

  test('its block renders inside the thumb, with the state', async function () {
    await render(
      <template>
        <Switch @name="theme" aria-label="Dark mode" as |s|>
          <Icon @icon={{if s.isChecked Moon Sun}} @name={{if s.isChecked "moon" "sun"}} />
        </Switch>
      </template>,
    )
    const theme = new SwitchHarness('theme')
    await theme.find(IconHarness, 'sun').read('exists').should.be.true()
    // inside the thumb
    await the(theme.thumb!.contains(theme.find(IconHarness, 'sun').element)).should.be.true()
    await theme.toggle()
    await theme.find(IconHarness, 'moon').read('exists').should.be.true()
    await a11yAudit()
  })

  test('keyboard: Tab reaches it, and a disabled one is passed over', async function () {
    await render(
      <template>
        <Switch @name="first" aria-label="First" />
        <Switch @name="off" @disabled={{true}} aria-label="Off" />
        <Switch @name="last" aria-label="Last" />
      </template>,
    )
    await tab()
    await new SwitchHarness('first').read('isFocused').should.be.true()
    // Space is left to the native button, which clicks
    await the(await pressKey(' ')).should.be.false()
    await tab()
    await new SwitchHarness('last').read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('in a form, @as, aria-invalid and the harness', async function () {
    await render(
      <template>
        <form id="settings">
          <Switch
            @name="terms"
            name="terms"
            aria-invalid="true"
            @required={{true}}
            aria-label="Terms"
          />
        </form>
        <Switch @name="span" @as="span" tabindex="0" aria-label="Span" />
      </template>,
    )

    const terms = new SwitchHarness('terms')
    await terms.read('isInvalid').should.be.true()
    await terms.read('isRequired').should.be.true()
    // aria-invalid:border-destructive
    await terms.styleOf('element', 'border-top-color').should.equal(resolved('var(--destructive)'))
    await terms.attributeOf('input', 'name').should.equal('terms')
    await terms.click()
    await the(terms.input!.checked).should.be.true()

    const span = new SwitchHarness('span')
    await span.tagNameOf().should.equal('span')
    await span.classesOf().should.include('jn-switch')
    await span.check()
    await span.read('isChecked').should.be.true()
    await span.uncheck()
    await span.read('isChecked').should.be.false()
    await span.focus()
    await span.read('isFocused').should.be.true()
    await span.blur()
    await a11yAudit()
  })
})
