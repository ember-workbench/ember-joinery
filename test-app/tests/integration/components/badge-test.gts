import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { getRootElement, render, rerender, settled } from '@ember/test-helpers'
import { LinkTo } from '@ember/routing'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowUpRight, BadgeCheck, Bookmark } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Badge,
  Icon,
  Spinner,
  asBadge,
  badgeAttributes,
  badgeClasses,
  type BadgeVariant,
} from '@ember-joinery/ember'
import { BadgeHarness, IconHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const VARIANTS: BadgeVariant[] = ['default', 'secondary', 'destructive', 'outline', 'ghost', 'link']

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** What a CSS colour (`var(--primary)`) computes to here, to compare with a rendered one. */
function color(value: string, property: 'color' | 'backgroundColor' = 'backgroundColor'): string {
  const probe = document.createElement('div')
  probe.style[property] = value
  getRootElement().append(probe)
  const computed = getComputedStyle(probe)[property]
  probe.remove()
  return computed
}

module('Integration | components | badge', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a span with upstream classes and data attributes', async function () {
    await render(
      <template>
        <Badge>Badge</Badge>
      </template>,
    )
    const badge = new BadgeHarness()
    await badge.tagNameOf().should.equal('span')
    await badge.textOf().should.equal('Badge')
    await badge.classesOf().should.include('jn-badge')
    await badge.classesOf().should.include('group/badge')
    await badge.classesOf().should.include('jn-badge-variant-default')
    await badge.attributeOf('element', 'data-slot').should.equal('badge')
    await badge.attributeOf('element', 'data-variant').should.equal('default')
    await badge.attributeOf('element', 'data-test-jn').should.equal('badge')
    // none without @name
    await badge.attributeOf('element', 'data-test-jn-name').should.be.null()
    await badge.read('text').should.equal('Badge')
    await badge.read('variant').should.equal('default')
    await badge.read('isLink').should.be.false()
    await badge.read('href').should.be.null()
    await a11yAudit()
  })

  test('every variant renders its class and data attribute, and looks its own', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Badge @variant={{variant}} @name={{variant}}>{{variant}}</Badge>
        {{/each}}
      </template>,
    )
    const backgrounds = new Set<string>()
    for (const variant of VARIANTS) {
      const badge = new BadgeHarness(variant)
      await badge.read('variant').should.equal(variant)
      await badge.classesOf().should.include(`jn-badge-variant-${variant}`)
      backgrounds.add(await badge.styleOf('element', 'background-color'))
    }
    const style = (name: string, property: string) =>
      new BadgeHarness(name).styleOf('element', property)
    // bg-primary
    await style('default', 'background-color').should.equal(color('var(--primary)'))
    await style('default', 'color').should.equal(color('var(--primary-foreground)', 'color'))
    await style('secondary', 'background-color').should.equal(color('var(--secondary)'))
    await style('outline', 'border-top-color').should.equal(color('var(--border)', 'color'))
    await style('destructive', 'color').should.equal(color('var(--destructive)', 'color'))
    // no fill until hover
    await style('ghost', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await style('link', 'color').should.equal(color('var(--primary)', 'color'))
    // the variants differ
    await the(backgrounds.size).should.not.be.below(4)
    await the(BadgeHarness.findAll()).should.have.length(VARIANTS.length)
    await a11yAudit()
  })

  test('its style sheet sizes it, without Tailwind', async function () {
    await render(
      <template>
        <Badge @name="plain">Badge</Badge>
        <Badge @name="icon" @variant="secondary">
          <Icon @icon={{BadgeCheck}} data-icon="inline-start" />
          Verified
        </Badge>
        <Badge @name="spinner" @variant="secondary">
          Generating
          <Spinner data-icon="inline-end" />
        </Badge>
      </template>,
    )
    const plain = (property: string) => new BadgeHarness('plain').styleOf('element', property)
    await plain('display').should.equal('inline-flex')
    // h-5, border included
    await plain('height').should.equal('20px')
    await plain('box-sizing').should.equal('border-box')
    // text-xs
    await plain('font-size').should.equal('12px')
    // font-medium
    await plain('font-weight').should.equal('500')
    await plain('white-space').should.equal('nowrap')
    await plain('overflow').should.equal('hidden')
    await plain('border-top-width').should.equal('1px')
    // border-transparent
    await plain('border-top-color').should.equal('rgba(0, 0, 0, 0)')
    // px-2
    await the(px(await plain('padding-left'))).should.equal(8)
    await the(px(await plain('padding-right'))).should.equal(8)
    // rounded-4xl: the theme's --radius × 2.6
    await plain('border-top-left-radius').should.equal('26px')

    const icon = new BadgeHarness('icon')
    const svg = icon.find(IconHarness)
    // [&>svg]:size-3!
    await svg.styleOf('element', 'width').should.equal('12px')
    await svg.styleOf('element', 'pointer-events').should.equal('none')
    // gap-1
    await icon.styleOf('element', 'column-gap').should.equal('4px')
    // has-data-[icon=inline-start]:ps-1.5
    await the(px(await icon.styleOf('element', 'padding-left'))).should.equal(6)

    const spinner = new BadgeHarness('spinner').find(SpinnerHarness)
    // the badge's size-3! beats the spinner's own size-4, as upstream's
    await spinner.styleOf('element', 'width').should.equal('12px')
    const paddingRight = await new BadgeHarness('spinner').styleOf('element', 'padding-right')
    // has-data-[icon=inline-end]:pe-1.5
    await the(px(paddingRight)).should.equal(6)
    await a11yAudit()
  })

  test('it takes attributes, and an app class adds to its own', async function () {
    await render(
      <template>
        <Badge @name="mine" class="mine" title="Mine" aria-label="Mine">Mine</Badge>
      </template>,
    )
    const badge = new BadgeHarness('mine')
    await badge.classesOf().should.include('mine')
    await badge.classesOf().should.include('jn-badge')
    await badge.attributeOf('element', 'title').should.equal('Mine')
    await badge.attributeOf('element', 'data-test-jn-name').should.equal('mine')
    await a11yAudit()
  })

  test('keyboard: a badge is not focusable, and a link badge is a link in the tab order', async function () {
    await render(
      <template>
        <Badge @name="plain">Plain</Badge>
        <Badge @name="link" @as="a" href="#link">Open Link
          <Icon @icon={{ArrowUpRight}} data-icon="inline-end" /></Badge>
      </template>,
    )
    const plain = new BadgeHarness('plain')
    // a span takes no focus
    await the(plain.element.tabIndex).should.equal(-1)

    const link = new BadgeHarness('link')
    await link.tagNameOf().should.equal('a')
    await link.attributeOf('element', 'href').should.equal('#link')
    await link.read('isLink').should.be.true()
    await link.read('href').should.equal('#link')
    // in the tab order: Enter follows it
    await the(link.element.tabIndex).should.equal(0)
    await link.focus()
    await link.read('isFocused').should.be.true()
    // a link takes no underline, as preflight gives upstream's
    await link.styleOf('element', 'text-decoration-line').should.equal('none')
    await link.blur()
    await link.read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('the asBadge modifier makes any element a badge, and follows its arguments', async function () {
    class State {
      @tracked variant: BadgeVariant = 'default'
    }
    const state = new State()
    await render(
      <template>
        <a href="#docs" {{asBadge variant=state.variant name="docs"}}>Docs</a>
      </template>,
    )
    const docs = new BadgeHarness('docs')
    await docs.tagNameOf().should.equal('a')
    await docs.classesOf().should.include('jn-badge')
    await docs.classesOf().should.include('group/badge')
    await docs.read('variant').should.equal('default')
    // styled as a badge
    await docs.styleOf('element', 'height').should.equal('20px')

    state.variant = 'outline'
    await settled()
    // the attributes follow
    await docs.read('variant').should.equal('outline')
    await docs.classesOf().should.include('jn-badge-variant-outline')
    await docs.classesOf().should.not.include('jn-badge-variant-default')
    await rerender()
    await a11yAudit()
  })

  test('the component and the modifier render the same classes and attributes', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Badge @variant={{variant}} @name="x" data-case="component">x</Badge>
          <span data-case="modifier" {{asBadge variant=variant name="x"}}>x</span>
        {{/each}}
        <Badge data-case="component">x</Badge>
        <span data-case="modifier" {{asBadge}}>x</span>
      </template>,
    )
    const components = FixtureHarness.byCase('component').elements
    const modifiers = FixtureHarness.byCase('modifier').elements
    await the(components).should.have.length(VARIANTS.length + 1)
    for (const [index, component] of components.entries()) {
      // each pair is the same
      await the(rendering(component)).should.eql(rendering(modifiers[index]!))
    }
    const first = FixtureHarness.byCase('component')
    await the(rendering(first.element).classes).should.eql(badgeClasses().split(' ').sort())
    for (const [name, value] of Object.entries(badgeAttributes({ name: 'x' }))) {
      // each attribute that badgeAttributes() gives
      await first.attributeOf('element', name).should.equal(value ?? null)
    }
    await a11yAudit()
  })

  test('<LinkTo {{asBadge}}> is a link that looks like a badge', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <LinkTo @route="index" class="mine" {{asBadge variant="secondary" name="home"}}>
          Home
        </LinkTo>
      </template>,
    )
    const home = new BadgeHarness('home')
    await home.tagNameOf().should.equal('a')
    await home.attributeOf('element', 'href').should.equal('/')
    await home.classesOf().should.include('mine')
    await home.read('variant').should.equal('secondary')
    await home.read('isLink').should.be.true()
    await home.styleOf('element', 'display').should.equal('inline-flex')
    await a11yAudit()
  })

  test('RTL: the narrower padding goes on the icon’s side, and the icon on the inline end', async function () {
    await render(
      <template>
        <Badge @name="ltr" @variant="outline">Bookmark
          <Icon @icon={{Bookmark}} data-icon="inline-end" /></Badge>
        <DirectionProvider @dir="rtl">
          <Badge @name="rtl" @variant="outline">إشارة مرجعية
            <Icon @icon={{Bookmark}} data-icon="inline-end" /></Badge>
        </DirectionProvider>
      </template>,
    )
    for (const [name, onTheRight] of [
      ['ltr', true],
      ['rtl', false],
    ] as const) {
      const badge = new BadgeHarness(name)
      const box = await badge.boxOf()
      const icon = await badge.find(IconHarness).boxOf()
      // the icon's side, for each direction
      await the(icon.left > box.left + box.width / 2).should.equal(onTheRight)
    }
    const padding = async (name: string) => {
      const badge = new BadgeHarness(name)
      return [
        px(await badge.styleOf('element', 'padding-left')),
        px(await badge.styleOf('element', 'padding-right')),
      ]
    }
    await the(await padding('ltr')).should.eql([8, 6])
    await the(await padding('rtl')).should.eql([6, 8])
    await a11yAudit()
  })
})
