import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowRight, Plus } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Button,
  Icon,
  asButton,
  buttonAttributes,
  buttonClasses,
  type ButtonSize,
  type ButtonVariant,
} from '@ember-joinery/ember'
import { ButtonHarness, IconHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const VARIANTS: ButtonVariant[] = [
  'default',
  'outline',
  'secondary',
  'ghost',
  'destructive',
  'link',
]
const SIZES: ButtonSize[] = ['default', 'xs', 'sm', 'lg', 'icon', 'icon-xs', 'icon-sm', 'icon-lg']

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

module('Integration | components | button', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a native button with upstream classes and data attributes', async function () {
    await render(
      <template>
        <Button>Button</Button>
      </template>,
    )
    const harness = new ButtonHarness()

    await harness.tagNameOf().should.equal('button')
    await harness.textOf().should.equal('Button')
    await harness.classesOf().should.include('jn-button')
    await harness.classesOf().should.include('group/button')
    await harness.classesOf().should.include('jn-button-variant-default')
    await harness.classesOf().should.include('jn-button-size-default')
    await harness.attributeOf('element', 'data-slot').should.equal('button')
    await harness.attributeOf('element', 'data-variant').should.equal('default')
    await harness.attributeOf('element', 'data-size').should.equal('default')
    // it leaves type to the caller, as upstream
    await harness.attributeOf('element', 'type').should.be.null()
    await harness.read('variant').should.equal('default')
    await harness.read('size').should.equal('default')
    await harness.read('label').should.equal('Button')
    await a11yAudit()
  })

  test('every variant and size renders its classes and data attributes', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Button @variant={{variant}} @name={{variant}}>{{variant}}</Button>
        {{/each}}
        {{#each SIZES as |size|}}
          <Button @size={{size}} @name="size-{{size}}" aria-label={{size}}>{{size}}</Button>
        {{/each}}
      </template>,
    )
    for (const variant of VARIANTS) {
      const harness = new ButtonHarness(variant)
      await harness.read('variant').should.equal(variant)
      await harness.classesOf().should.include(`jn-button-variant-${variant}`)
    }
    for (const size of SIZES) {
      const harness = new ButtonHarness(`size-${size}`)
      await harness.read('size').should.equal(size)
      await harness.classesOf().should.include(`jn-button-size-${size}`)
    }
    await the(ButtonHarness.findAll()).should.have.length(VARIANTS.length + SIZES.length)
    await a11yAudit()
  })

  test('its style sheet sizes and colours it, without Tailwind', async function () {
    await render(
      <template>
        <Button @name="default">Default</Button>
        <Button @name="outline" @variant="outline">Outline</Button>
        <Button @name="icon" @size="icon" aria-label="Add"><Icon @icon={{Plus}} /></Button>
        <Button @name="sm" @size="sm">Small</Button>
      </template>,
    )
    const style = (name: string) => getComputedStyle(new ButtonHarness(name).element)

    // h-8, border included
    await the(style('default').height).should.equal('32px')
    await the(style('default').boxSizing).should.equal('border-box')
    await the(style('default').display).should.equal('inline-flex')
    await the(style('default').fontWeight).should.equal('500')
    // text-sm
    await the(style('default').fontSize).should.equal('14px')
    // it takes the page's font, as preflight gives upstream's
    await the(style('default').fontFamily).should.equal(getComputedStyle(document.body).fontFamily)
    await the(style('default').borderTopWidth).should.equal('1px')
    // rounded-lg: the theme's --radius
    await the(style('default').borderTopLeftRadius).should.equal('10px')
    // the variants differ
    await the(style('default').backgroundColor).should.not.equal(style('outline').backgroundColor)
    // size-8
    await the(style('icon').width).should.equal('32px')
    await the(style('icon').height).should.equal('32px')
    const svg = new ButtonHarness('icon').find(IconHarness)
    // an icon without a size- class is size-4
    await svg.styleOf('element', 'width').should.equal('16px')
    // h-7
    await the(style('sm').height).should.equal('28px')
    await a11yAudit()
  })

  test('it takes attributes and listeners, and a disabled button ignores clicks', async function () {
    let clicks = 0
    const count = () => clicks++
    await render(
      <template>
        <Button @name="save" type="submit" class="mine" {{on "click" count}}>Save</Button>
        <Button @name="off" disabled {{on "click" count}}>Off</Button>
      </template>,
    )
    const save = new ButtonHarness('save')
    await save.attributeOf('element', 'type').should.equal('submit')
    await save.classesOf().should.include('mine')
    await save.classesOf().should.include('jn-button')

    await save.click()
    // the listener ran
    await the(clicks).should.equal(1)

    const off = new ButtonHarness('off')
    await off.read('isDisabled').should.be.true()
    await save.read('isDisabled').should.be.false()
    await off.click().catch(() => undefined)
    // the disabled button ignored the click
    await the(clicks).should.equal(1)
    // disabled:opacity-50
    await off.styleOf('element', 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('keyboard: it is a native button in the tab order, so Enter and Space activate it', async function () {
    await render(
      <template>
        <Button @name="first">First</Button>
        <Button @name="second" disabled>Second</Button>
      </template>,
    )
    const first = new ButtonHarness('first')
    // in the tab order
    await the(first.element.tabIndex).should.equal(0)
    // a native <button>: the browser activates it on Enter and Space (APG Button)
    await the(Boolean(first.element instanceof HTMLButtonElement)).should.be.true()
    await first.focus()
    await first.read('isFocused').should.be.true()
    await first.blur()
    await first.read('isFocused').should.be.false()

    const second = new ButtonHarness('second')
    second.element.focus()
    // a disabled button takes no focus
    await second.read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('@as renders another tag with the same classes and attributes', async function () {
    await render(
      <template>
        <Button @as="a" @variant="outline" href="/login">Login</Button>
      </template>,
    )
    const harness = new ButtonHarness()
    await harness.tagNameOf().should.equal('a')
    await harness.attributeOf('element', 'href').should.equal('/login')
    await harness.textOf().should.equal('Login')
    await harness.classesOf().should.include('jn-button-variant-outline')
    await harness.read('variant').should.equal('outline')
    // a link takes no underline, as preflight gives upstream's
    await harness.styleOf('element', 'text-decoration-line').should.equal('none')
    await a11yAudit()
  })

  test('the asButton modifier makes any element a button, and follows its arguments', async function () {
    class State {
      @tracked variant: ButtonVariant = 'default'
    }
    const state = new State()
    await render(
      <template>
        <a href="/docs" {{asButton variant=state.variant size="sm" name="docs"}}>Docs</a>
      </template>,
    )
    const docs = new ButtonHarness('docs')
    await docs.tagNameOf().should.equal('a')
    await docs.classesOf().should.include('jn-button')
    await docs.classesOf().should.include('jn-button-size-sm')
    await docs.read('variant').should.equal('default')
    await docs.read('size').should.equal('sm')
    // styled as a button
    await docs.styleOf('element', 'height').should.equal('28px')

    state.variant = 'outline'
    await settled()
    // the attributes follow
    await docs.read('variant').should.equal('outline')
    await docs.classesOf().should.include('jn-button-variant-outline')
    await docs.classesOf().should.not.include('jn-button-variant-default')
    await rerender()
    await a11yAudit()
  })

  test('the component and the modifier render the same classes and attributes', async function () {
    const cases = VARIANTS.flatMap(variant => SIZES.map(size => ({ variant, size })))
    await render(
      <template>
        {{#each cases as |c|}}
          <Button
            @variant={{c.variant}}
            @size={{c.size}}
            @name="x"
            aria-label="x"
            data-case="component"
          />
          <button
            type="button"
            aria-label="x"
            data-case="modifier"
            {{asButton variant=c.variant size=c.size name="x"}}
          ></button>
        {{/each}}
        <Button aria-label="x" data-case="component" />
        <button type="button" aria-label="x" data-case="modifier" {{asButton}}></button>
      </template>,
    )
    const marked = FixtureHarness.byCase('component')
    const components = marked.elements
    const modifiers = FixtureHarness.byCase('modifier').elements
    await the(components).should.have.length(cases.length + 1)
    for (const [index, component] of components.entries()) {
      const modified = rendering(modifiers[index]!)
      // The component leaves type to the caller; this button sets its own.
      delete modified.attributes['type']
      // each case: the same
      await the(rendering(component)).should.eql(modified)
    }

    // And both are what the functions say, for code of your own.
    const [first] = components
    await the(rendering(first!).classes).should.eql(
      buttonClasses({ variant: 'default', size: 'default' }).split(' ').sort(),
    )
    for (const [name, value] of Object.entries(
      buttonAttributes({ variant: 'default', size: 'default', name: 'x' }),
    )) {
      // each attribute
      await marked.attributeOf(first!, name).should.equal(value ?? null)
    }
    // none without a name
    await marked.attributeOf(components.at(-1)!, 'data-test-jn-name').should.be.null()
    await a11yAudit()
  })

  test('<LinkTo {{asButton}}> is a link that looks like a button', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <LinkTo @route="index" class="mine" {{asButton variant="outline" size="sm" name="home"}}>
          Home
        </LinkTo>
      </template>,
    )
    const home = new ButtonHarness('home')
    await home.tagNameOf().should.equal('a')
    await home.attributeOf('element', 'href').should.equal('/')
    await home.textOf().should.equal('Home')
    await home.classesOf().should.include('jn-button')
    await home.classesOf().should.include('jn-button-variant-outline')
    await home.classesOf().should.include('jn-button-size-sm')
    // the element's own classes stay
    await home.classesOf().should.include('mine')
    await home.attributeOf('element', 'data-slot').should.equal('button')
    await home.read('variant').should.equal('outline')
    await home.read('size').should.equal('sm')
    await home.read('label').should.equal('Home')
    const style = getComputedStyle(home.element)
    // h-7
    await the(style.height).should.equal('28px')
    await the(style.display).should.equal('inline-flex')
    await the(style.textDecorationLine).should.equal('none')
    await a11yAudit()
  })

  test('RTL: an icon on the inline end gets the narrower padding on its side', async function () {
    await render(
      <template>
        <Button @name="ltr" @variant="outline">Submit
          <Icon @icon={{ArrowRight}} data-icon="inline-end" /></Button>
        <DirectionProvider @dir="rtl">
          <Button @name="rtl" @variant="outline">إرسال
            <Icon @icon={{ArrowRight}} data-icon="inline-end" /></Button>
        </DirectionProvider>
      </template>,
    )
    const ltr = getComputedStyle(new ButtonHarness('ltr').element)
    const rtl = getComputedStyle(new ButtonHarness('rtl').element)
    // px-2.5 (10px), with has-data-[icon=inline-end]:pe-2 (8px) on the icon's side.
    // left to right, the end is on the right
    await the(px(ltr.paddingRight)).should.equal(8)
    await the(px(ltr.paddingLeft)).should.equal(10)
    // right to left, the end is on the left
    await the(px(rtl.paddingLeft)).should.equal(8)
    await the(px(rtl.paddingRight)).should.equal(10)
    await a11yAudit()
  })

  test('the harness reads its name, pressed state and disabled link', async function (assert) {
    await render(
      <template>
        <span id="caption">Go to the files</span>
        <Button @name="icon" @size="icon" aria-label="Add"><Icon @icon={{Plus}} /></Button>
        <Button @name="labelled" aria-labelledby="caption">Go</Button>
        <Button @name="toggle" aria-pressed="true">Bold</Button>
        <Button @name="link" @as="a" href="#" aria-disabled="true">Link</Button>
      </template>,
    )
    await the(new ButtonHarness('icon').label).should.equal('Add')
    await the(new ButtonHarness('icon').text).should.equal('')
    await the(new ButtonHarness('labelled').label).should.equal('Go to the files')
    await the(new ButtonHarness('toggle').isPressed).should.be.true()
    await the(new ButtonHarness('icon').isPressed).should.equal(undefined)
    await the(new ButtonHarness('link').isDisabled).should.be.true()
    assert.throws(() => new ButtonHarness('missing').element, /no button "missing" found/)
    await a11yAudit()
  })
})
