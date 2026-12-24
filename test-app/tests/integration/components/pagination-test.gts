import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering as partRendering } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowLeft } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Pagination, paginationLinkAttributes, paginationLinkClasses } from '@ember-joinery/ember'
import { PaginationHarness, tab, the } from '@ember-joinery/test-support'
import { Pages } from 'test-app/tests/helpers/harnesses/components/pagination'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** An element's classes and attributes (but the test's own markers and `href`), to compare two. */
function rendering(element: Element): { classes: string[]; attributes: Record<string, string> } {
  const attributes: Record<string, string> = {}
  for (const { name, value } of element.attributes) {
    if (!['class', 'data-test-modifier', 'data-test-component', 'href', 'id'].includes(name))
      attributes[name] = value
  }
  // The part's classes; a router link adds its own (`ember-view`, `active`).
  const classes = [...element.classList].filter(name => /^(jn-|group\/)/.test(name)).sort()
  return { classes, attributes }
}

/** The test's own element with `data-test-<id>`, the nth in the document. */
const fixture = (id: string, index = 0) => new FixtureHarness(id, index)

module('Integration | components | pagination', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream anatomy: a named nav, a list, and links that are Buttons', async function () {
    await render(
      <template>
        <Pagination class="mine" as |p|>
          <p.Content>
            <p.Item><p.Previous href="#1" /></p.Item>
            <p.Item><p.Link href="#1">1</p.Link></p.Item>
            <p.Item><p.Link href="#2" @isActive={{true}}>2</p.Link></p.Item>
            <p.Item><p.Ellipsis /></p.Item>
            <p.Item><p.Next href="#3" /></p.Item>
          </p.Content>
        </Pagination>
      </template>,
    )
    const pagination = new Pages()
    await pagination.tagNameOf('element').should.equal('nav')
    await pagination.classesOf('element').should.include('jn-pagination')
    await pagination.classesOf('element').should.include('mine')
    await pagination.attributeOf('element', 'role').should.equal('navigation')
    // upstream's default
    await pagination.attributeOf('element', 'aria-label').should.equal('pagination')
    await pagination.attributeOf('element', 'data-slot').should.equal('pagination')
    await pagination.tagNameOf('content').should.equal('ul')
    await pagination.classesOf('content').should.include('jn-pagination-content')
    await pagination.attributeOf('content', 'data-slot').should.equal('pagination-content')
    await pagination.tagNameOf('item').should.equal('li')
    // jn-<data-slot>, where upstream gives no class
    await pagination.classesOf('item').should.include('jn-pagination-item')
    await pagination.attributeOf('item', 'data-slot').should.equal('pagination-item')

    const [one, two] = pagination.pageElements
    await pagination.tagNameOf(one!).should.equal('a')
    await pagination.attributeOf(one!, 'href').should.equal('#1')
    await pagination.classesOf(one!).should.include('jn-button')
    await pagination.classesOf(one!).should.include('group/button')
    await pagination.classesOf(one!).should.include('jn-button-variant-ghost')
    await pagination.classesOf(one!).should.include('jn-button-size-icon')
    await pagination.classesOf(one!).should.include('jn-pagination-link')
    await pagination.attributeOf(one!, 'data-slot').should.equal('pagination-link')
    await pagination.attributeOf(one!, 'data-variant').should.equal('ghost')
    await pagination.attributeOf(one!, 'data-size').should.equal('icon')
    // none without @isActive, as upstream
    await pagination.attributeOf(one!, 'data-active').should.be.null()
    await pagination.attributeOf(one!, 'aria-current').should.be.null()
    // the current page is outlined
    await pagination.classesOf(two!).should.include('jn-button-variant-outline')
    await pagination.attributeOf(two!, 'data-variant').should.equal('outline')
    await pagination.attributeOf(two!, 'data-active').should.equal('true')
    await pagination.attributeOf(two!, 'aria-current').should.equal('page')

    await pagination.tagNameOf('previous').should.equal('a')
    await pagination.classesOf('previous').should.include('jn-pagination-link')
    await pagination.classesOf('previous').should.include('jn-pagination-previous')
    await pagination.classesOf('previous').should.include('jn-button-size-default')
    await pagination.attributeOf('previous', 'aria-label').should.equal('Go to previous page')
    await pagination.attributeOf('previous', 'data-slot').should.equal('pagination-link')
    await pagination.textOf('previous').should.equal('Previous')
    await pagination.classesOf('previousIcon').should.include('jn-rtl-flip')
    await pagination.attributeOf('previousIcon', 'data-icon').should.equal('inline-start')
    // chevron-left
    await pagination.attributeOf('previousIconPath', 'd').should.equal('m15 18-6-6 6-6')
    await pagination.classesOf('previousText').should.include('jn-pagination-previous-text')

    await pagination.classesOf('next').should.include('jn-pagination-next')
    await pagination.attributeOf('next', 'aria-label').should.equal('Go to next page')
    await pagination.textOf('next').should.equal('Next')
    await pagination.tagNameOf('nextIcon').should.equal('svg')
    await pagination.attributeOf('nextIcon', 'data-icon').should.equal('inline-end')
    await pagination.classesOf('nextIcon').should.include('jn-rtl-flip')
    await pagination.classesOf('nextText').should.include('jn-pagination-next-text')

    await pagination.tagNameOf('ellipsis').should.equal('span')
    await pagination.classesOf('ellipsis').should.include('jn-pagination-ellipsis')
    await pagination.attributeOf('ellipsis', 'data-slot').should.equal('pagination-ellipsis')
    await pagination.attributeOf('ellipsis', 'aria-hidden').should.equal('true')
    await pagination.textOf('ellipsisLabel').should.equal('More pages')

    await pagination.read('pages').should.eql(['1', '2'])
    await pagination.read('current').should.equal('2')
    await pagination.read('hasEllipsis').should.be.true()
    await a11yAudit()
  })

  test('its style sheet lays it out, without Tailwind', async function () {
    await render(
      <template>
        <div style="width: 600px">
          <Pagination as |p|>
            <p.Content>
              <p.Item><p.Previous href="#1" /></p.Item>
              <p.Item><p.Link href="#1">1</p.Link></p.Item>
              <p.Item><p.Link href="#2" @isActive={{true}}>2</p.Link></p.Item>
              <p.Item><p.Ellipsis /></p.Item>
              <p.Item><p.Next href="#3" /></p.Item>
            </p.Content>
          </Pagination>
        </div>
      </template>,
    )
    const pagination = new Pages()

    await pagination.styleOf('element', 'display').should.equal('flex')
    // justify-center
    await pagination.styleOf('element', 'justify-content').should.equal('center')
    // w-full
    await the(px(await pagination.styleOf('element', 'width'))).should.equal(600)
    const navBox = await pagination.boxOf()
    const contentBox = await pagination.boxOf('content')
    // the links are centred
    await the(
      Math.abs(contentBox.left - navBox.left - (navBox.right - contentBox.right)),
    ).should.be.below(1)

    await pagination.styleOf('content', 'display').should.equal('flex')
    await pagination.styleOf('content', 'align-items').should.equal('center')
    // gap-0.5
    await pagination.styleOf('content', 'column-gap').should.equal('2px')
    // no markers, as preflight gives upstream
    await pagination.styleOf('content', 'list-style-type').should.equal('none')

    const [one, two] = pagination.pageElements
    // a page link is an icon-sized Button
    await pagination.styleOf(one!, 'width').should.equal('32px')
    await pagination.styleOf(one!, 'height').should.equal('32px')
    // ghost: no border colour
    await pagination.styleOf(one!, 'border-top-color').should.equal('rgba(0, 0, 0, 0)')
    // outline: a border
    await pagination.styleOf(two!, 'border-top-color').should.not.equal('rgba(0, 0, 0, 0)')
    await pagination.styleOf(one!, 'text-decoration-line').should.equal('none')

    // size default
    await pagination.styleOf('previous', 'height').should.equal('32px')
    // ps-1.5!, over the inline-start icon’s ps-2
    await pagination.styleOf('previous', 'padding-left').should.equal('6px')
    // px-2.5
    await pagination.styleOf('previous', 'padding-right').should.equal('10px')
    // pe-1.5!
    await pagination.styleOf('next', 'padding-right').should.equal('6px')
    await pagination.styleOf('next', 'padding-left').should.equal('10px')
    // size-4
    await pagination.styleOf('previousIcon', 'width').should.equal('16px')
    // sm:block: the text shows at this width
    await pagination.styleOf('previousText', 'display').should.equal('block')

    // size-8
    await pagination.styleOf('ellipsis', 'width').should.equal('32px')
    await pagination.styleOf('ellipsis', 'display').should.equal('flex')
    await pagination.styleOf('ellipsisIcon', 'width').should.equal('16px')
    await a11yAudit()
  })

  test('the strings, the icons and the sizes are arguments', async function () {
    await render(
      <template>
        <Pagination @label="Pages" as |p|>
          <p.Content>
            <p.Item>
              <p.Previous href="#1" @text="Back" @label="Back a page" @icon={{ArrowLeft}} />
            </p.Item>
            <p.Item><p.Link href="#1" @size="sm">1</p.Link></p.Item>
            <p.Item><p.Ellipsis @label="Skipped pages" /></p.Item>
            <p.Item>
              <p.Next href="#2" @size="lg" @text="Onward" @label="Onward to the next page" />
            </p.Item>
          </p.Content>
        </Pagination>
      </template>,
    )
    const pagination = new Pages()
    await pagination.read('label').should.equal('Pages')
    await pagination.textOf('previous').should.equal('Back')
    await pagination.attributeOf('previous', 'aria-label').should.equal('Back a page')
    // arrow-left
    await pagination.attributeOf('previousIconPath', 'd').should.equal('m12 19-7-7 7-7')
    await pagination.attributeOf(pagination.page('1'), 'data-size').should.equal('sm')
    await pagination.classesOf(pagination.page('1')).should.include('jn-button-size-sm')
    await pagination.textOf('next').should.equal('Onward')
    await pagination.attributeOf('next', 'data-size').should.equal('lg')
    await pagination.textOf('ellipsisLabel').should.equal('Skipped pages')
    await pagination.read('isCurrent', '1').should.be.false()
    await pagination.read('current').should.be.null()
    await a11yAudit()
  })

  test('keyboard: the links are in the tab order, the ellipsis is not', async function () {
    await render(
      <template>
        <button type="button" data-test-before>Before</button>
        <Pagination as |p|>
          <p.Content>
            <p.Item><p.Previous href="#1" /></p.Item>
            <p.Item><p.Link href="#1">1</p.Link></p.Item>
            <p.Item><p.Ellipsis /></p.Item>
            <p.Item><p.Link href="#9" @isActive={{true}}>9</p.Link></p.Item>
            <p.Item><p.Next href="#9" /></p.Item>
          </p.Content>
        </Pagination>
      </template>,
    )
    const pagination = new Pages()
    await fixture('before').locate().focus()
    const visited: (string | null)[] = []
    for (let step = 0; step < 4; step++) {
      await tab()
      visited.push(
        document.activeElement!.getAttribute('aria-label') ??
          document.activeElement!.textContent!.trim(),
      )
    }
    await the(visited).should.eql(['Go to previous page', '1', '9', 'Go to next page'])
    await pagination.isFocusedAt('next').should.be.true()
    await a11yAudit()
  })

  test('the link modifiers make a router link a page link, rendering what the components do', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <Pagination as |p|>
          <p.Content>
            <p.Item>
              <LinkTo @route="index" data-test-modifier {{p.link isActive=true}}>2</LinkTo>
            </p.Item>
            <p.Item><p.Link href="#2" data-test-component @isActive={{true}}>2</p.Link></p.Item>
            <p.Item>
              <a href="#1" data-test-modifier {{p.previous}}>Previous</a>
            </p.Item>
            <p.Item><p.Previous href="#1" data-test-component /></p.Item>
            <p.Item><a href="#3" data-test-modifier {{p.next size="sm"}}>Next</a></p.Item>
            <p.Item><p.Next href="#3" data-test-component @size="sm" /></p.Item>
          </p.Content>
        </Pagination>
      </template>,
    )
    await fixture('modifier').read('count').should.equal(3)
    for (const index of [0, 1, 2]) {
      // `${index}: the same`
      await the(rendering(fixture('modifier', index).element)).should.eql(
        rendering(fixture('component', index).element),
      )
    }
    const pagination = new Pages()
    await pagination.attributeOf(pagination.pageElements[0]!, 'href').should.equal('/')
    await pagination.read('current').should.equal('2')

    // And both are what the functions say, for code of your own (less the `ember-view` class
    // Ember 6.12 gives a part, which the shared helper leaves out).
    await the(partRendering(fixture('component', 0).element).classes).should.eql(
      paginationLinkClasses('link', { isActive: true }).split(' ').sort(),
    )
    for (const [name, value] of Object.entries(paginationLinkAttributes('next', { size: 'sm' }))) {
      // name
      await fixture('component', 2)
        .attributeOf('element', name)
        .should.equal(value ?? null)
    }
    await a11yAudit()
  })

  test('RTL: the links run right to left, the arrows point the other way, and the padding follows', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Pagination as |p|>
            <p.Content>
              <p.Item><p.Previous href="#1" @text="السابق" /></p.Item>
              <p.Item><p.Link href="#1">١</p.Link></p.Item>
              <p.Item><p.Next href="#2" @text="التالي" /></p.Item>
            </p.Content>
          </Pagination>
        </DirectionProvider>
      </template>,
    )
    const pagination = new Pages()
    const previous = await pagination.boxOf('previous')
    const next = await pagination.boxOf('next')
    // previous is on the right
    await the(previous.left > next.left).should.be.true()
    await pagination.styleOf('previousIcon', 'rotate').should.equal('180deg')
    await pagination.styleOf('nextIcon', 'rotate').should.equal('180deg')
    // ps-1.5!: on the right
    await pagination.styleOf('previous', 'padding-right').should.equal('6px')
    // pe-1.5!: on the left
    await pagination.styleOf('next', 'padding-left').should.equal('6px')
    const icon = await pagination.boxOf('previousIcon')
    // its arrow is at the inline start, the right
    await the(icon.left > previous.left + previous.width / 2).should.be.true()
    await a11yAudit()
  })

  test('the harness follows links and says what is missing', async function (assert) {
    const clicked: string[] = []
    const record = (event: Event) => {
      event.preventDefault()
      clicked.push((event.currentTarget as HTMLElement).getAttribute('href')!)
    }
    await render(
      <template>
        <Pagination @name="results" as |p|>
          <p.Content>
            <p.Item><p.Previous href="#1" {{on "click" record}} /></p.Item>
            <p.Item><p.Link href="#1" {{on "click" record}}>1</p.Link></p.Item>
            <p.Item><p.Link href="#2" @isActive={{true}} {{on "click" record}}>2</p.Link></p.Item>
            <p.Item><p.Link href="#3" {{on "click" record}}>3</p.Link></p.Item>
            <p.Item><p.Next href="#3" {{on "click" record}} /></p.Item>
          </p.Content>
        </Pagination>
      </template>,
    )
    const pagination = new PaginationHarness('results')
    await pagination.read('pages').should.eql(['1', '2', '3'])
    await pagination.read('isCurrent', '2').should.be.true()
    await pagination.read('hasEllipsis').should.be.false()
    await pagination.goTo('3')
    await pagination.goToPrevious()
    await pagination.goToNext()
    await the(clicked).should.eql(['#3', '#1', '#3'])
    assert.throws(
      () => pagination.page('7'),
      /no page "7" in pagination "results" \(it has 1, 2, 3\)/,
    )
    await a11yAudit()
  })
})
