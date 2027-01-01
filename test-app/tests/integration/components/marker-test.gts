import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BookOpenCheck, GitBranch, Search } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Button,
  Icon,
  Marker,
  MarkerContent,
  MarkerIcon,
  Spinner,
  asMarker,
  markerAttributes,
  markerClasses,
  type MarkerVariant,
} from '@ember-joinery/ember'
import { ButtonHarness, SpinnerHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Mark } from 'test-app/tests/helpers/harnesses/components/marker'

const VARIANTS: MarkerVariant[] = ['default', 'separator', 'border']

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

module('Integration | components | marker', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Marker @name="branch" as |m|>
          <m.Icon><Icon @icon={{GitBranch}} /></m.Icon>
          <m.Content>Switched to a new branch</m.Content>
        </Marker>
      </template>,
    )
    const marker = new Mark('branch')
    await marker.tagNameOf('element').should.equal('div')
    await marker.classesOf('element').should.include('jn-marker')
    // the marker its content looks for
    await marker.classesOf('element').should.include('group/marker')
    await marker.classesOf('element').should.include('jn-marker-variant-default')
    await marker.attributeOf('element', 'data-slot').should.equal('marker')
    // upstream's default
    await marker.attributeOf('element', 'data-variant').should.equal('default')
    // presentational unless you give it a role
    await marker.attributeOf('element', 'role').should.be.null()
    await marker.tagNameOf('icon').should.equal('span')
    await marker.classesOf('icon').should.include('jn-marker-icon')
    await marker.attributeOf('icon', 'data-slot').should.equal('marker-icon')
    // decoration: the content carries the meaning
    await marker.attributeOf('icon', 'aria-hidden').should.equal('true')
    await marker.tagNameOf('content').should.equal('span')
    await marker.classesOf('content').should.include('jn-marker-content')
    await marker.attributeOf('content', 'data-slot').should.equal('marker-content')
    await marker.read('text').should.equal('Switched to a new branch')
    await marker.read('label').should.equal('Switched to a new branch')
    await marker.read('variant').should.equal('default')
    await marker.read('hasIcon').should.be.true()
    await marker.read('isStatus').should.be.false()
    await marker.read('role').should.be.null()
    await a11yAudit()
  })

  test('the style sheet styles it: a muted row, its icon at 16px', async function () {
    await render(
      <template>
        <Marker @name="files" as |m|>
          <m.Icon><Icon @icon={{Search}} /></m.Icon>
          <m.Content>Explored 4 files</m.Content>
        </Marker>
        <p data-test-text>Body text</p>
      </template>,
    )
    const marker = new Mark('files')
    await marker.styleOf('element', 'display').should.equal('flex')
    await marker.styleOf('element', 'align-items').should.equal('center')
    // gap-2
    await marker.styleOf('element', 'column-gap').should.equal('8px')
    // text-sm
    await marker.styleOf('element', 'font-size').should.equal('14px')
    // min-h-4
    await the(px(await marker.styleOf('element', 'min-height'))).should.equal(16)
    await marker.styleOf('element', 'text-align').should.equal('start')
    await marker.styleOf('element', 'position').should.equal('relative')
    // text-muted-foreground
    await marker
      .styleOf('element', 'color')
      .should.not.equal(await new FixtureHarness('text').styleOf('element', 'color'))
    // size-4
    await the(px(await marker.styleOf('icon', 'width'))).should.equal(16)
    await marker.styleOf('icon', 'flex-shrink').should.equal('0')
    await marker.styleOf('iconSvg', 'width').should.equal('16px')
    await marker.styleOf('content', 'overflow-wrap').should.equal('break-word')
    await a11yAudit()
  })

  test('every variant renders its classes, and the style sheet draws its lines', async function () {
    await render(
      <template>
        <div style="width: 384px">
          {{#each VARIANTS as |variant|}}
            <Marker @variant={{variant}} @name={{variant}} as |m|>
              <m.Content>A {{variant}} marker</m.Content>
            </Marker>
          {{/each}}
        </div>
      </template>,
    )
    for (const variant of VARIANTS) {
      const marker = new Mark(variant)
      await marker.read('variant').should.equal(variant)
      await marker.classesOf('element').should.include(`jn-marker-variant-${variant}`)
    }
    const separator = new Mark('separator')
    for (const pseudo of ['::before', '::after']) {
      // the pseudo-element: h-px
      await separator.styleOf('element', 'height', pseudo).should.equal('1px')
      // the pseudo-element: flex-1
      await separator.styleOf('element', 'flex-grow', pseudo).should.equal('1')
      // the pseudo-element: bg-border
      await separator
        .styleOf('element', 'background-color', pseudo)
        .should.not.equal('rgba(0, 0, 0, 0)')
    }
    await separator.styleOf('element', 'margin-inline-end', '::before').should.equal('4px')
    await separator.styleOf('element', 'margin-inline-start', '::after').should.equal('4px')
    // group-data-[variant=separator]/marker:flex-none
    await separator.styleOf('content', 'flex-grow').should.equal('0')
    await separator.styleOf('content', 'text-align').should.equal('center')
    const box = await separator.boxOf()
    const text = await separator.boxOf('content')
    // the label in the middle
    await the(Math.abs(text.left - box.left - (box.right - text.right))).should.not.be.above(1)

    const border = new Mark('border')
    // border-b
    await border.styleOf('element', 'border-bottom-width').should.equal('1px')
    // pb-2
    await border.styleOf('element', 'padding-bottom').should.equal('8px')
    const plain = new Mark('default')
    await plain.styleOf('element', 'border-bottom-width').should.equal('0px')
    // no lines on a default marker
    await plain.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })

  test('a status marker: your role, with a spinner in its icon', async function () {
    await render(
      <template>
        <Marker role="status" @name="thinking" as |m|>
          <m.Icon><Spinner /></m.Icon>
          <m.Content>Compacting conversation</m.Content>
        </Marker>
      </template>,
    )
    const marker = new Mark('thinking')
    await marker.read('isStatus').should.be.true()
    await marker.read('role').should.equal('status')
    await marker.read('text').should.equal('Compacting conversation')
    await marker.find(SpinnerHarness).read('label').should.equal('Loading')
    // the spinner keeps its own size: its jn-size-4 marker leaves it alone
    await marker.styleOf('iconSvg', 'width').should.equal('16px')
    await a11yAudit()
  })

  test('@as="a" makes it a link, underlined, in the tab order', async function () {
    await render(
      <template>
        <Button @name="before">Before</Button>
        <Marker @as="a" href="#links-and-buttons" @name="pull" as |m|>
          <m.Icon><Icon @icon={{GitBranch}} /></m.Icon>
          <m.Content>View the pull request</m.Content>
        </Marker>
      </template>,
    )
    const marker = new Mark('pull')
    await marker.tagNameOf('element').should.equal('a')
    await marker.attributeOf('element', 'href').should.equal('#links-and-buttons')
    await marker.read('isLink').should.be.true()
    await marker.read('href').should.equal('#links-and-buttons')
    // [a]:underline
    await marker.styleOf('element', 'text-decoration-line').should.equal('underline')
    // [a]:underline-offset-3
    await marker.styleOf('element', 'text-underline-offset').should.equal('3px')

    await new ButtonHarness('before').focus()
    await tab()
    // Tab reaches it
    await marker.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('@as="button": a native button, which Enter and Space press', async function () {
    let clicks = 0
    const revert = () => clicks++
    await render(
      <template>
        <Marker @as="button" type="button" @name="revert" {{on "click" revert}} as |m|>
          <m.Icon><Icon @icon={{GitBranch}} /></m.Icon>
          <m.Content>Revert this change</m.Content>
        </Marker>
      </template>,
    )
    const marker = new Mark('revert')
    await marker.read('isButton').should.be.true()
    await marker.read('isLink').should.be.false()
    await marker.read('href').should.be.null()
    // in the tab order
    await the(marker.element.tabIndex).should.equal(0)
    // w-full
    await marker
      .styleOf('element', 'width')
      .should.equal(await marker.styleOf(marker.element.parentElement, 'width'))
    await marker.focus()
    await marker.read('isFocused').should.be.true()
    await marker.click()
    await the(clicks).should.equal(1)
    await a11yAudit()
  })

  test('the asMarker modifier makes any element a marker, and follows its arguments', async function () {
    class State {
      @tracked variant: MarkerVariant = 'default'
    }
    const state = new State()
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <LinkTo @route="index" class="mine" {{asMarker variant=state.variant name="home"}}>
          <MarkerIcon><Icon @icon={{BookOpenCheck}} /></MarkerIcon>
          <MarkerContent>Open the docs</MarkerContent>
        </LinkTo>
      </template>,
    )
    const home = new Mark('home')
    await home.tagNameOf('element').should.equal('a')
    await home.attributeOf('element', 'href').should.equal('/')
    await home.classesOf('element').should.include('mine')
    await home.classesOf('element').should.include('jn-marker')
    await home.classesOf('element').should.include('jn-marker-variant-default')
    // the parts it exports work inside it
    await home.read('text').should.equal('Open the docs')
    await home.read('hasIcon').should.be.true()
    await home.attributeOf('icon', 'aria-hidden').should.equal('true')
    await home.styleOf('element', 'display').should.equal('flex')

    state.variant = 'border'
    await settled()
    // the attributes follow
    await home.read('variant').should.equal('border')
    await home.classesOf('element').should.include('jn-marker-variant-border')
    await a11yAudit()
  })

  test('the component and the modifier render the same classes and attributes', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Marker @variant={{variant}} @name="x" data-case="component" />
          <div data-case="modifier" {{asMarker variant=variant name="x"}}></div>
        {{/each}}
        <span {{asMarker}} data-case="bare"></span>
      </template>,
    )
    const cases = FixtureHarness.byCase('component')
    const components = cases.elements
    const modifiers = FixtureHarness.byCase('modifier').elements
    await the(components).should.have.length(VARIANTS.length)
    for (const [index, component] of components.entries()) {
      // each pair: the same
      await the(rendering(component)).should.eql(rendering(modifiers[index]!))
    }
    await the(rendering(components[0]!).classes).should.eql(markerClasses().split(' ').sort())
    for (const [name, value] of Object.entries(markerAttributes({ name: 'x' }))) {
      // the attribute of that name
      await cases.attributeOf(components[0]!, name).should.equal(value ?? null)
    }
    const [bare] = FixtureHarness.byCase('bare').elements
    await cases.attributeOf(bare!, 'data-variant').should.equal('default')
    await cases.attributeOf(bare!, 'data-test-jn-name').should.be.null()
    await a11yAudit()
  })

  test('parts take @as, and their modifiers make your own element the part', async function () {
    await render(
      <template>
        <Marker @name="own" class="flex-col" as |m|>
          <i {{m.icon}}><Icon @icon={{BookOpenCheck}} /></i>
          <m.Content @as="strong">Syncing completed</m.Content>
        </Marker>
      </template>,
    )
    const own = new Mark('own')
    await own.tagNameOf('icon').should.equal('i')
    await own.classesOf('icon').should.include('jn-marker-icon')
    await own.attributeOf('icon', 'aria-hidden').should.equal('true')
    await own.attributeOf('icon', 'data-slot').should.equal('marker-icon')
    await own.tagNameOf('content').should.equal('strong')
    await own.classesOf('content').should.include('jn-marker-content')
    // your class adds to its own
    await own.classesOf('element').should.include('flex-col')
    await a11yAudit()
  })

  test('RTL: the icon comes first on the right, and a separator keeps its label centred', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 384px">
            <Marker @name="rtl" as |m|>
              <m.Icon><Icon @icon={{GitBranch}} /></m.Icon>
              <m.Content>تم التبديل إلى فرع جديد</m.Content>
            </Marker>
            <Marker @variant="separator" @name="rtl-separator" as |m|>
              <m.Content>اليوم</m.Content>
            </Marker>
          </div>
        </DirectionProvider>
      </template>,
    )
    const marker = new Mark('rtl')
    const icon = await marker.boxOf('icon')
    // the icon on the right, the content to its left
    await the(icon.left).should.be.above((await marker.boxOf('content')).left)
    // text-start: from the right
    await the(Math.round(icon.right)).should.equal(Math.round((await marker.boxOf()).right))
    const separator = new Mark('rtl-separator')
    // me-1 is on the left in RTL
    await separator.styleOf('element', 'margin-right', '::before').should.equal('0px')
    await separator.styleOf('element', 'margin-left', '::before').should.equal('4px')
    await a11yAudit()
  })

  test('the harness throws for a missing part, and reads an aria-label as its name', async function (assert) {
    await render(
      <template>
        {{! A div without a role can't be named, so an icon-only marker takes one that can. }}
        <Marker role="img" aria-label="Synced" @name="synced" as |m|>
          {{! eslint-disable-next-line ember/template-require-presentational-children -- The icon is the picture. }}
          <m.Icon><Icon @icon={{BookOpenCheck}} /></m.Icon>
        </Marker>
        <Marker @name="plain" as |m|><m.Content>Plain</m.Content></Marker>
      </template>,
    )
    const synced = new Mark('synced')
    await synced.read('label').should.equal('Synced')
    await synced.read('text').should.equal('')
    assert.throws(() => synced.content, /no "content" part found in marker "synced"/)
    const plain = new Mark('plain')
    await plain.read('hasIcon').should.be.false()
    assert.throws(() => plain.icon, /no "icon" part found/)
    await a11yAudit()
  })
})
