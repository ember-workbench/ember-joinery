import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Bookmark, Italic } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Icon,
  Toggle,
  asToggle,
  toggleAttributes,
  toggleClasses,
  type ToggleSize,
  type ToggleVariant,
} from '@ember-joinery/ember'
import { ToggleHarness, the } from '@ember-joinery/test-support'
import { IconToggleHarness } from 'test-app/tests/helpers/harnesses/components/toggle'

const VARIANTS: ToggleVariant[] = ['default', 'outline']
const SIZES: ToggleSize[] = ['default', 'sm', 'lg']

const px = (value: string) => Number.parseFloat(value)

/** A colour, resolved by the browser, to compare two. */
function colour(value: string): string {
  const probe = document.createElement('span')
  probe.style.backgroundColor = value
  document.body.append(probe)
  const resolved = getComputedStyle(probe).backgroundColor
  probe.remove()
  return resolved
}

class State {
  @tracked pressed = false
  set = (pressed: boolean) => (this.pressed = pressed)
}

module('Integration | components | toggle', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a toggle button with upstream classes and data attributes', async function () {
    await render(
      <template>
        <Toggle aria-label="Toggle italic">Italic</Toggle>
      </template>,
    )
    const toggle = new ToggleHarness()
    await toggle.tagNameOf('element').should.equal('button')
    await toggle.attributeOf('element', 'type').should.equal('button')
    await toggle.classesOf('element').should.include('jn-toggle')
    await toggle.classesOf('element').should.include('group/toggle')
    await toggle.classesOf('element').should.include('jn-toggle-variant-default')
    await toggle.classesOf('element').should.include('jn-toggle-size-default')
    await toggle.attributeOf('element', 'data-slot').should.equal('toggle')
    await toggle.attributeOf('element', 'data-variant').should.equal('default')
    await toggle.attributeOf('element', 'data-size').should.equal('default')
    await toggle.attributeOf('element', 'aria-pressed').should.equal('false')
    await toggle.attributeOf('element', 'data-state').should.equal('off')
    await toggle.read('variant').should.equal('default')
    await toggle.read('size').should.equal('default')
    await toggle.read('label').should.equal('Toggle italic')
    await a11yAudit()
  })

  test('every variant and size renders its classes and data attributes', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          {{#each SIZES as |size|}}
            <Toggle
              @variant={{variant}}
              @size={{size}}
              @name="{{variant}}-{{size}}"
            >{{size}}</Toggle>
          {{/each}}
        {{/each}}
      </template>,
    )
    for (const variant of VARIANTS) {
      for (const size of SIZES) {
        const toggle = new ToggleHarness(`${variant}-${size}`)
        await toggle.read('variant').should.equal(variant)
        await toggle.read('size').should.equal(size)
        await toggle.classesOf('element').should.include(`jn-toggle-variant-${variant}`)
        await toggle.classesOf('element').should.include(`jn-toggle-size-${size}`)
      }
    }
    await a11yAudit()
  })

  test('its style sheet sizes and colours it, without Tailwind', async function () {
    await render(
      <template>
        <Toggle @name="default">Default</Toggle>
        <Toggle @name="outline" @variant="outline">Outline</Toggle>
        <Toggle @name="sm" @size="sm" @variant="outline">Small<Icon @icon={{Italic}} /></Toggle>
        <Toggle @name="lg" @size="lg" @variant="outline">Large</Toggle>
        <Toggle @name="icon" aria-label="Bookmark"><Icon @icon={{Bookmark}} /></Toggle>
      </template>,
    )
    const style = (name: string, property: string) =>
      new ToggleHarness(name).styleOf('element', property)
    await style('default', 'display').should.equal('inline-flex')
    // h-8
    await style('default', 'height').should.equal('32px')
    // min-w-8
    await style('default', 'min-width').should.equal('32px')
    // px-2.5
    await style('default', 'padding-left').should.equal('10px')
    // text-sm
    await style('default', 'font-size').should.equal('14px')
    // font-medium
    await style('default', 'font-weight').should.equal('500')
    // rounded-lg
    await style('default', 'border-top-left-radius').should.equal('10px')
    // bg-transparent
    await style('default', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await style('default', 'border-top-width').should.equal('0px')
    // border
    await style('outline', 'border-top-width').should.equal('1px')
    // border-input
    await style('outline', 'border-top-color').should.equal(colour('var(--input)'))
    // h-7
    await style('sm', 'height').should.equal('28px')
    // text-[0.8rem]
    await style('sm', 'font-size').should.equal('12.8px')
    // rounded-[min(var(--radius-md),12px)]
    await style('sm', 'border-top-left-radius').should.equal('8px')
    // h-9
    await style('lg', 'height').should.equal('36px')
    // an sm icon is size-3.5
    await new IconToggleHarness('sm').styleOf('icon', 'width').should.equal('14px')
    // an icon is size-4
    await new IconToggleHarness('icon').styleOf('icon', 'width').should.equal('16px')
    // px-2.5 either side of a size-4 icon
    await style('icon', 'width').should.equal('36px')
    await a11yAudit()
  })

  test('pressed, it takes the muted background', async function () {
    await render(
      <template>
        {{! The background eases in (transition-all); read where it ends. }}
        <style>
          [data-slot="toggle"] {
            transition: none !important;
          }
        </style>
        <Toggle @name="on" @defaultPressed={{true}}>On</Toggle>
        <Toggle @name="off">Off</Toggle>
      </template>,
    )
    const on = new ToggleHarness('on')
    await on.read('isPressed').should.be.true()
    await on.read('state').should.equal('on')
    await on.styleOf('element', 'background-color').should.equal(colour('var(--muted)'))
    const off = new ToggleHarness('off')
    await off.toggle()
    await off.read('isPressed').should.be.true()
    await off.styleOf('element', 'background-color').should.equal(colour('var(--muted)'))
    await a11yAudit()
  })

  test('controlled: @pressed and @onPressedChange', async function () {
    const state = new State()
    await render(
      <template>
        <Toggle @pressed={{state.pressed}} @onPressedChange={{state.set}}>Bold</Toggle>
      </template>,
    )
    const bold = new ToggleHarness()
    await bold.toggle()
    await the(state.pressed).should.be.true()
    state.pressed = false
    await settled()
    await bold.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('disabled: dimmed, and a press does nothing', async function () {
    await render(
      <template>
        <Toggle @disabled={{true}}>Disabled</Toggle>
      </template>,
    )
    const toggle = new ToggleHarness()
    await toggle.read('isDisabled').should.be.true()
    // disabled:opacity-50
    await toggle.styleOf('element', 'opacity').should.equal('0.5')
    await toggle.toggle().catch(() => undefined)
    await toggle.read('isPressed').should.be.false()
    await a11yAudit()
  })

  test('keyboard: a native button in the tab order', async function () {
    await render(
      <template>
        <Toggle>Bold</Toggle>
      </template>,
    )
    const toggle = new ToggleHarness()
    await the(toggle.element.tabIndex).should.equal(0)
    await toggle.focus()
    await toggle.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('@as renders another tag with the same classes and attributes', async function () {
    await render(
      <template>
        <Toggle @as="span" @variant="outline" role="button" tabindex="0">Span</Toggle>
      </template>,
    )
    const toggle = new ToggleHarness()
    await toggle.tagNameOf('element').should.equal('span')
    await toggle.classesOf('element').should.include('jn-toggle-variant-outline')
    await toggle.toggle()
    await toggle.read('isPressed').should.be.true()
    await a11yAudit()
  })

  test('the asToggle modifier makes your own element a toggle, with the same look', async function () {
    const state = new State()
    await render(
      <template>
        <button
          type="button"
          data-case="modifier"
          {{asToggle
            pressed=state.pressed
            onPressedChange=state.set
            variant="outline"
            size="sm"
            name="own"
          }}
        >Own</button>
        <Toggle
          @variant="outline"
          @size="sm"
          @name="own-component"
          data-case="component"
        >Own</Toggle>
      </template>,
    )
    const own = new ToggleHarness('own')
    await own.read('variant').should.equal('outline')
    await own.read('size').should.equal('sm')
    // styled as a toggle
    await own.styleOf('element', 'height').should.equal('28px')
    await own.read('isPressed').should.be.false()
    await own.toggle()
    // it asked, and the state came back
    await own.read('isPressed').should.be.true()

    state.pressed = false
    await settled()
    const modified = rendering(own.element)
    const component = rendering(new ToggleHarness('own-component').element)
    modified.attributes['data-test-jn-name'] = 'own-component'
    // the component and the modifier render the same
    await the(modified).should.eql(component)
    await the(component.classes).should.eql(
      toggleClasses({ variant: 'outline', size: 'sm' }).split(' ').sort(),
    )
    await the(toggleAttributes({ variant: 'outline' })['data-variant']).should.eql('outline')
    await a11yAudit()
  })

  test('RTL: an icon on the inline start gets the narrower padding on its side', async function () {
    await render(
      <template>
        <Toggle @name="ltr" @variant="outline"><Icon
            @icon={{Bookmark}}
            data-icon="inline-start"
          />Bookmark</Toggle>
        <DirectionProvider @dir="rtl">
          <Toggle @name="rtl" @variant="outline"><Icon
              @icon={{Bookmark}}
              data-icon="inline-start"
            />إشارة مرجعية</Toggle>
        </DirectionProvider>
      </template>,
    )
    const ltr = getComputedStyle(new ToggleHarness('ltr').element)
    const rtl = getComputedStyle(new ToggleHarness('rtl').element)
    // px-2.5 (10px), with has-data-[icon=inline-start]:ps-2 (8px) on the icon's side.
    // left to right, the start is on the left
    await the(px(ltr.paddingLeft)).should.equal(8)
    await the(px(ltr.paddingRight)).should.equal(10)
    // right to left, the start is on the right
    await the(px(rtl.paddingRight)).should.equal(8)
    await the(px(rtl.paddingLeft)).should.equal(10)
    await a11yAudit()
  })
})
