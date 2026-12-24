import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { getRootElement, render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Dot, Slash } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Breadcrumb, Icon } from '@ember-joinery/ember'
import { BreadcrumbHarness, IconHarness, tab, the } from '@ember-joinery/test-support'
import { Breadcrumbs } from 'test-app/tests/helpers/harnesses/components/breadcrumb'

/** The colour a token resolves to here, as the browser computes it. */
function token(name: string): string {
  const probe = document.createElement('span')
  probe.style.color = `var(${name})`
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | components | breadcrumb', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream anatomy: a named nav, a list of crumbs, and their parts', async function () {
    await render(
      <template>
        <Breadcrumb class="mine" as |b|>
          <b.List>
            <b.Item><b.Link href="#home">Home</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Ellipsis /></b.Item>
            <b.Separator />
            <b.Item><b.Page>Breadcrumb</b.Page></b.Item>
          </b.List>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new Breadcrumbs()
    await breadcrumb.tagNameOf('element').should.equal('nav')
    await breadcrumb.classesOf('element').should.include('jn-breadcrumb')
    await breadcrumb.classesOf('element').should.include('mine')
    await breadcrumb.attributeOf('element', 'data-slot').should.equal('breadcrumb')
    // upstream's default
    await breadcrumb.attributeOf('element', 'aria-label').should.equal('breadcrumb')

    const list = breadcrumb.part('list')
    await breadcrumb.tagNameOf(list).should.equal('ol')
    await breadcrumb.classesOf(list).should.include('jn-breadcrumb-list')
    await breadcrumb.attributeOf(list, 'data-slot').should.equal('breadcrumb-list')

    const item = breadcrumb.part('item')
    await breadcrumb.tagNameOf(item).should.equal('li')
    await breadcrumb.classesOf(item).should.include('jn-breadcrumb-item')
    await breadcrumb.attributeOf(item, 'data-slot').should.equal('breadcrumb-item')

    const link = breadcrumb.part('link')
    await breadcrumb.tagNameOf(link).should.equal('a')
    await breadcrumb.classesOf(link).should.include('jn-breadcrumb-link')
    await breadcrumb.attributeOf(link, 'data-slot').should.equal('breadcrumb-link')
    await breadcrumb.attributeOf(link, 'href').should.equal('#home')

    const page = breadcrumb.part('page')
    await breadcrumb.tagNameOf(page).should.equal('span')
    await breadcrumb.classesOf(page).should.include('jn-breadcrumb-page')
    await breadcrumb.attributeOf(page, 'data-slot').should.equal('breadcrumb-page')
    await breadcrumb.attributeOf(page, 'role').should.equal('link')
    await breadcrumb.attributeOf(page, 'aria-disabled').should.equal('true')
    await breadcrumb.attributeOf(page, 'aria-current').should.equal('page')

    const [separator] = breadcrumb.separators
    await breadcrumb.tagNameOf(separator!).should.equal('li')
    await breadcrumb.classesOf(separator!).should.include('jn-breadcrumb-separator')
    await breadcrumb.attributeOf(separator!, 'data-slot').should.equal('breadcrumb-separator')
    await breadcrumb.attributeOf(separator!, 'role').should.equal('presentation')
    await breadcrumb.attributeOf(separator!, 'aria-hidden').should.equal('true')
    const chevron = breadcrumb.iconIn(separator!)!
    await breadcrumb.classesOf(chevron).should.include('lucide')
    await breadcrumb.classesOf(chevron).should.include('jn-rtl-flip')
    // lucide's chevron-right
    await breadcrumb.attributeOf(breadcrumb.pathIn(chevron), 'd').should.equal('m9 18 6-6-6-6')

    const ellipsis = breadcrumb.part('ellipsis')
    await breadcrumb.tagNameOf(ellipsis).should.equal('span')
    await breadcrumb.classesOf(ellipsis).should.include('jn-breadcrumb-ellipsis')
    await breadcrumb.attributeOf(ellipsis, 'data-slot').should.equal('breadcrumb-ellipsis')
    await breadcrumb.attributeOf(ellipsis, 'role').should.equal('presentation')
    await breadcrumb.attributeOf(ellipsis, 'aria-hidden').should.equal('true')
    // lucide's ellipsis
    await breadcrumb.locate(breadcrumb.iconIn(ellipsis)).should.not.be.absent()
    await breadcrumb.textOf('ellipsisLabel').should.equal('More')

    await breadcrumb.read('items').should.eql(['Home', '', 'Breadcrumb'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await breadcrumb.read('isCollapsed').should.be.true()
    await a11yAudit()
  })

  test('its style sheet lays it out, without Tailwind', async function () {
    await render(
      <template>
        <Breadcrumb as |b|>
          <b.List>
            <b.Item><b.Link href="#home">Home</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Ellipsis /></b.Item>
            <b.Separator />
            <b.Item><b.Page>Breadcrumb</b.Page></b.Item>
          </b.List>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new Breadcrumbs()
    const list = breadcrumb.part('list')
    await breadcrumb.styleOf(list, 'display').should.equal('flex')
    await breadcrumb.styleOf(list, 'flex-wrap').should.equal('wrap')
    await breadcrumb.styleOf(list, 'align-items').should.equal('center')
    // gap-1.5
    await breadcrumb.styleOf(list, 'column-gap').should.equal('6px')
    // text-sm
    await breadcrumb.styleOf(list, 'font-size').should.equal('14px')
    // text-muted-foreground
    await breadcrumb.styleOf(list, 'color').should.equal(token('--muted-foreground'))
    // no markers, as preflight gives upstream
    await breadcrumb.styleOf(list, 'list-style-type').should.equal('none')
    await breadcrumb.styleOf(list, 'padding-left').should.equal('0px')

    const item = breadcrumb.part('item')
    // inline-flex, which a flex row makes flex
    await breadcrumb.styleOf(item, 'display').should.equal('flex')
    await breadcrumb.styleOf(item, 'align-items').should.equal('center')
    // gap-1
    await breadcrumb.styleOf(item, 'column-gap').should.equal('4px')

    const link = breadcrumb.part('link')
    // transition-colors
    await breadcrumb.styleOf(link, 'transition-property').should.include('color')
    // a link takes no underline, as preflight's
    await breadcrumb.styleOf(link, 'text-decoration-line').should.equal('none')

    const page = breadcrumb.part('page')
    // text-foreground
    await breadcrumb.styleOf(page, 'color').should.equal(token('--foreground'))
    // font-normal
    await breadcrumb.styleOf(page, 'font-weight').should.equal('400')

    const chevron = breadcrumb.iconIn(breadcrumb.separators[0]!)
    // [&>svg]:size-3.5
    await breadcrumb.styleOf(chevron, 'width').should.equal('14px')
    await breadcrumb.styleOf(chevron, 'height').should.equal('14px')

    const ellipsis = breadcrumb.part('ellipsis')
    // size-5
    await breadcrumb.styleOf(ellipsis, 'width').should.equal('20px')
    await breadcrumb.styleOf(ellipsis, 'height').should.equal('20px')
    await breadcrumb.styleOf(ellipsis, 'display').should.equal('flex')
    // [&>svg]:size-4
    await breadcrumb.styleOf(breadcrumb.iconIn(ellipsis), 'width').should.equal('16px')
    await a11yAudit()
  })

  test('a separator shows its block or @icon, and the strings are arguments', async function () {
    await render(
      <template>
        <Breadcrumb @label="You are here" as |b|>
          <b.List>
            <b.Item><b.Link href="#home">Home</b.Link></b.Item>
            <b.Separator data-case="block"><Icon @icon={{Dot}} @name="dot" /></b.Separator>
            <b.Item><b.Ellipsis @label="Hidden crumbs" /></b.Item>
            <b.Separator data-case="icon" @icon={{Slash}} />
            <b.Item><b.Link href="#docs">Docs</b.Link></b.Item>
            <b.Separator data-case="text">/</b.Separator>
            <b.Item><b.Page>Breadcrumb</b.Page></b.Item>
          </b.List>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new Breadcrumbs()
    await breadcrumb.read('label').should.equal('You are here')
    const [block, icon, text] = breadcrumb.separators
    // its own icon, in place of the chevron
    await breadcrumb.find(IconHarness, 'dot').read('isDecorative').should.be.true()
    // only its own icon
    await breadcrumb.read('iconCountIn', block!).should.equal(1)
    await breadcrumb.classesOf(breadcrumb.iconIn(icon!)).should.include('jn-rtl-flip')
    // lucide's slash
    await breadcrumb.attributeOf(breadcrumb.pathIn(icon!), 'd').should.equal('M22 2 2 22')
    await breadcrumb.textOf(text!).should.equal('/')
    await breadcrumb.locate(breadcrumb.iconIn(text!)).should.be.absent()
    // sized as the chevron
    await breadcrumb.styleOf(breadcrumb.iconIn(block!), 'width').should.equal('14px')
    await breadcrumb.textOf('ellipsisLabel').should.equal('Hidden crumbs')
    await a11yAudit()
  })

  test('keyboard: the links are in the tab order; the current page and separators are not', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <Breadcrumb as |b|>
          <b.List>
            <b.Item><b.Link href="#home">Home</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Link href="#components">Components</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Page>Breadcrumb</b.Page></b.Item>
          </b.List>
        </Breadcrumb>
        <button type="button" data-test-after>After</button>
      </template>,
    )
    const breadcrumb = new BreadcrumbHarness()
    await fixture('before').locate().focus()
    await tab()
    await breadcrumb.isFocusedAt(breadcrumb.link('Home')).should.be.true()
    await tab()
    await breadcrumb.isFocusedAt(breadcrumb.link('Components')).should.be.true()
    await tab()
    // past the page, which goes nowhere
    await fixture('after').isFocusedAt().should.be.true()
    await tab({ shift: true })
    await breadcrumb.isFocusedAt(breadcrumb.link('Components')).should.be.true()
    await a11yAudit()
  })

  test('a link takes @as, and the link modifier makes a router link a crumb', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <Breadcrumb as |b|>
          <b.List>
            <b.Item>
              <LinkTo @route="index" class="mine" {{b.link}}>Home</LinkTo>
            </b.Item>
            <b.Separator />
            <b.Item><b.Link @as="button" type="button">Components</b.Link></b.Item>
            <b.Separator />
            <b.Item><span {{b.page}}>Breadcrumb</span></b.Item>
          </b.List>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new BreadcrumbHarness()
    const home = breadcrumb.link('Home')
    await breadcrumb.attributeOf(home, 'href').should.equal('/')
    await breadcrumb.classesOf(home).should.include('mine')
    await breadcrumb.classesOf(home).should.include('jn-breadcrumb-link')
    await breadcrumb.attributeOf(home, 'data-slot').should.equal('breadcrumb-link')
    const button = breadcrumb.parts('link')[1]!
    await breadcrumb.tagNameOf(button).should.equal('button')
    await breadcrumb.classesOf(button).should.include('jn-breadcrumb-link')
    const page = breadcrumb.part('page')
    await breadcrumb.attributeOf(page, 'aria-current').should.equal('page')
    await breadcrumb.attributeOf(page, 'role').should.equal('link')
    await breadcrumb.read('current').should.equal('Breadcrumb')
    // styled as the page
    await breadcrumb.styleOf(page, 'color').should.equal(token('--foreground'))
    await a11yAudit()
  })

  test('RTL: the crumbs run right to left, and the chevron points left', async function () {
    await render(
      <template>
        <Breadcrumb @name="ltr" @label="Path" as |b|>
          <b.List>
            <b.Item><b.Link href="#home">Home</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Page>Breadcrumb</b.Page></b.Item>
          </b.List>
        </Breadcrumb>
        <DirectionProvider @dir="rtl">
          <Breadcrumb @name="rtl" @label="المسار" as |b|>
            <b.List>
              <b.Item><b.Link href="#home">الرئيسية</b.Link></b.Item>
              <b.Separator />
              <b.Item><b.Page>مسار التنقل</b.Page></b.Item>
            </b.List>
          </Breadcrumb>
        </DirectionProvider>
      </template>,
    )
    const ltr = new Breadcrumbs('ltr')
    const rtl = new Breadcrumbs('rtl')
    const [ltrFirst, ltrLast] = await Promise.all(ltr.itemElements.map(item => ltr.boxOf(item)))
    const [rtlFirst, rtlLast] = await Promise.all(rtl.itemElements.map(item => rtl.boxOf(item)))
    // left to right, the first crumb is on the left
    await the(ltrFirst!.left).should.be.below(ltrLast!.left)
    // right to left, it is on the right
    await the(rtlFirst!.left).should.be.above(rtlLast!.left)

    const rotation = (harness: Breadcrumbs) =>
      harness.styleOf(harness.iconIn(harness.separators[0]!), 'rotate')
    await rotation(ltr).should.equal('none')
    // jn-rtl-flip: rtl:rotate-180
    await rotation(rtl).should.equal('180deg')
    await a11yAudit()
  })

  test('the harness reads the crumbs, follows a link and says what is missing', async function (assert) {
    let followed = ''
    const follow = (event: Event) => {
      event.preventDefault()
      followed = (event.currentTarget as HTMLAnchorElement).textContent!.trim()
    }
    await render(
      <template>
        <Breadcrumb @name="path" as |b|>
          <b.List>
            <b.Item><b.Link href="#home" {{on "click" follow}}>Home</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Link href="#components" {{on "click" follow}}>Components</b.Link></b.Item>
            <b.Separator />
            <b.Item><b.Page>Breadcrumb</b.Page></b.Item>
          </b.List>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new BreadcrumbHarness('path')
    await breadcrumb.read('items').should.eql(['Home', 'Components', 'Breadcrumb'])
    await breadcrumb.read('links').should.eql(['Home', 'Components'])
    await breadcrumb.read('separators').should.have.length(2)
    await breadcrumb.read('isCollapsed').should.be.false()
    await breadcrumb.clickLink('Components')
    await the(followed).should.equal('Components')
    assert.throws(() => breadcrumb.link('Docs'), /no link "Docs" in breadcrumb "path"/)
    await a11yAudit()
  })
})
