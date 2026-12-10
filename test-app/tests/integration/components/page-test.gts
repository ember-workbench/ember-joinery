import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Page } from '@ember-joinery/ember'
import { ButtonHarness, PageHarness, the } from '@ember-joinery/test-support'
import { ParagraphPage } from 'test-app/tests/helpers/harnesses/components/page'

const box = (element: Element) => element.getBoundingClientRect()

/** How much the test container is drawn scaled down: a rendered box is that much smaller. */
function scale(): number {
  const container = getRootElement() as HTMLElement
  return container.getBoundingClientRect().width / container.offsetWidth
}
const style = (element: Element) => getComputedStyle(element)

module('Integration | components | page', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a header with its nav, title, description and actions, over a body', async function () {
    await render(
      <template>
        <Page @name="contacts" as |page|>
          <page.Header>
            <page.Nav><Button @variant="ghost" @name="back">Back</Button></page.Nav>
            <page.Title>Contacts</page.Title>
            <page.Description>Everyone you have talked to.</page.Description>
            <page.Actions><Button @name="add">Add contact</Button></page.Actions>
            <page.HeaderFooter>Filters</page.HeaderFooter>
          </page.Header>
          <page.Body><p>No contacts yet.</p></page.Body>
        </Page>
      </template>,
    )
    const page = new PageHarness('contacts')
    await page.tagNameOf('element').should.equal('div')
    await page.attributeOf('element', 'data-jn-page').should.not.be.null()
    await page.attributeOf('element', 'data-variant').should.equal('panel')
    await page.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await page.read('variant').should.equal('panel')
    await page.read('title').should.equal('Contacts')
    await page.read('description').should.equal('Everyone you have talked to.')
    await page.tagNameOf('header').should.equal('header')
    await page.tagNameOf('titleElement').should.equal('h1')
    await page.read('isHeaderSticky').should.be.false()
    // what it holds is found
    await page.find(ButtonHarness, 'add').read('label').should.equal('Add contact')

    // the nav is before the title
    await the(box(page.nav).right <= box(page.titleElement).left).should.be.true()
    // the actions are after it
    await the(box(page.actions).left >= box(page.titleElement).right).should.be.true()
    // the footer runs under them
    await the(box(page.headerFooter).top >= box(page.actions).bottom - 1).should.be.true()
    // the body is under the header
    await the(box(page.body).top >= box(page.header).bottom - 1).should.be.true()
    // the style sheet styles it
    await page.styleOf('titleElement', 'font-weight').should.equal('600')
    await page.styleOf('body', 'padding-left').should.equal('24px')
    await page.styleOf('header', 'border-bottom-width').should.equal('1px')
    await a11yAudit()
  })

  test('a header without a nav or actions leaves no gap for them', async function () {
    await render(
      <template>
        <Page as |page|>
          <page.Header><page.Title @as="h2">Inbox</page.Title></page.Header>
          <page.Body>Mail</page.Body>
        </Page>
      </template>,
    )
    const page = new PageHarness()
    // @as picks the heading level
    await page.tagNameOf('titleElement').should.equal('h2')
    // the title starts at the inset
    await the(
      Math.round((box(page.titleElement).left - box(page.header).left) / scale()),
    ).should.equal(Math.round(parseFloat(style(page.header).paddingLeft)))
    await page.read('description').should.equal('')
    await a11yAudit()
  })

  test('the settings variant keeps the body in a readable column', async function () {
    await render(
      <template>
        <div style="width: 1200px">
          <Page @variant="settings" as |page|>
            <page.Header><page.Title>Settings</page.Title></page.Header>
            <page.Body><p>Profile</p></page.Body>
          </Page>
        </div>
      </template>,
    )
    const page = new ParagraphPage()
    await page.read('variant').should.equal('settings')
    // 48rem and its insets
    await page.styleOf('body', 'max-width').should.equal('816px')
    const middle = (element: Element) => (box(element).left + box(element).right) / 2
    // centred
    await the(Math.abs(middle(page.body) - middle(page.element))).should.be.below(1)
    const content = page.paragraph
    // the title lines up with the content
    await the(Math.abs(box(page.titleElement).left - box(content).left)).should.be.below(1)
    await a11yAudit()
  })

  test('a sticky header is a material that stays at the top', async function () {
    await render(
      <template>
        <Page @as="section" aria-label="Activity" as |page|>
          <page.Header @sticky={{true}}><page.Title>Activity</page.Title></page.Header>
          <page.Body>Events</page.Body>
        </Page>
      </template>,
    )
    const page = new PageHarness()
    // @as picks the page element
    await page.tagNameOf('element').should.equal('section')
    await page.read('isHeaderSticky').should.be.true()
    await page.classesOf('header').should.include('jn-material')
    await page.attributeOf('header', 'data-material').should.equal('bar')
    await page.attributeOf('header', 'data-scroll-edge').should.equal('hard')
    await page.styleOf('header', 'position').should.equal('sticky')
    // at the top, outside an app shell
    await page.styleOf('header', 'top').should.equal('0px')
    await a11yAudit()
  })

  test('right to left, the actions are on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Page as |page|>
            <page.Header>
              <page.Nav><Button @variant="ghost">رجوع</Button></page.Nav>
              <page.Title>جهات الاتصال</page.Title>
              <page.Actions><Button>إضافة</Button></page.Actions>
            </page.Header>
            <page.Body>لا شيء</page.Body>
          </Page>
        </DirectionProvider>
      </template>,
    )
    const page = new PageHarness()
    // the nav is on the right
    await the(box(page.nav).left >= box(page.titleElement).right).should.be.true()
    // the actions on the left
    await the(box(page.actions).right <= box(page.titleElement).left).should.be.true()
    await a11yAudit()
  })
})
