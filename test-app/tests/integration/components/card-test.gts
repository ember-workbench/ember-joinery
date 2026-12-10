import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { LinkTo } from '@ember/routing'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Card, type CardSize } from '@ember-joinery/ember'
import { ButtonHarness, CardHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const SIZES: CardSize[] = ['default', 'sm']

// A 1×1 grey PNG, so an image renders without the network.
const IMAGE =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=='

module('Integration | components | card', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Card as |c|>
          <c.Header>
            <c.Title>Card Title</c.Title>
            <c.Description>Card Description</c.Description>
            <c.Action>Card Action</c.Action>
          </c.Header>
          <c.Content>
            <p>Card Content</p>
          </c.Content>
          <c.Footer>
            <p>Card Footer</p>
          </c.Footer>
        </Card>
      </template>,
    )
    const card = new CardHarness()

    await card.tagNameOf().should.equal('div')
    await card.classesOf().should.include('jn-card')
    // the marker its parts look for
    await card.classesOf().should.include('group/card')
    await card.attributeOf('element', 'data-slot').should.equal('card')
    await card.attributeOf('element', 'data-size').should.equal('default')
    await card.attributeOf('element', 'data-test-jn').should.equal('card')
    await card.classesOf('header').should.include('jn-card-header')
    await card.classesOf('header').should.include('group/card-header')
    await card.attributeOf('header', 'data-slot').should.equal('card-header')
    await card.classesOf(card.part('title')).should.include('jn-card-title')
    // the heading font, as upstream marks it
    await card.classesOf(card.part('title')).should.include('jn-font-heading')
    await card.attributeOf(card.part('title'), 'data-slot').should.equal('card-title')
    await card.classesOf(card.part('description')).should.include('jn-card-description')
    await card.attributeOf(card.part('description'), 'data-slot').should.equal('card-description')
    await card.classesOf('action').should.include('jn-card-action')
    await card.attributeOf('action', 'data-slot').should.equal('card-action')
    await card.classesOf('content').should.include('jn-card-content')
    await card.attributeOf('content', 'data-slot').should.equal('card-content')
    await card.classesOf('footer').should.include('jn-card-footer')
    await card.attributeOf('footer', 'data-slot').should.equal('card-footer')
    await card.read('title').should.equal('Card Title')
    await card.read('description').should.equal('Card Description')
    await card.read('size').should.equal('default')
    await a11yAudit()
  })

  test('every size renders its data attribute, and sm is tighter', async function () {
    await render(
      <template>
        {{#each SIZES as |size|}}
          <Card @size={{size}} @name={{size}} as |c|>
            <c.Header><c.Title>{{size}}</c.Title></c.Header>
            <c.Content>Content</c.Content>
          </Card>
        {{/each}}
      </template>,
    )
    for (const size of SIZES) {
      await the(new CardHarness(size).size).should.equal(size)
    }
    const normal = new CardHarness('default')
    const small = new CardHarness('sm')
    // --card-spacing: 4
    await normal.styleOf('element', 'padding-top').should.equal('16px')
    // --card-spacing: 3
    await small.styleOf('element', 'padding-top').should.equal('12px')
    await normal.styleOf('element', 'row-gap').should.equal('16px')
    await small.styleOf('element', 'row-gap').should.equal('12px')
    await normal.styleOf('content', 'padding-left').should.equal('16px')
    await small.styleOf('content', 'padding-left').should.equal('12px')
    // text-base
    await the(getComputedStyle(normal.part('title')).fontSize).should.equal('16px')
    // text-sm in sm
    await the(getComputedStyle(small.part('title')).fontSize).should.equal('14px')
    await a11yAudit()
  })

  test('its style sheet lays it out, without Tailwind', async function () {
    await render(
      <template>
        <Card @name="full" as |c|>
          <c.Header>
            <c.Title>Login to your account</c.Title>
            <c.Description>Enter your email below</c.Description>
            <c.Action><Button @variant="link">Sign Up</Button></c.Action>
          </c.Header>
          <c.Content>Content</c.Content>
          <c.Footer><Button>Login</Button></c.Footer>
        </Card>
        <Card @name="image" as |c|>
          <img src={{IMAGE}} alt="Event cover" width="320" height="180" data-test-cover />
          <c.Header><c.Title>With an image</c.Title></c.Header>
        </Card>
      </template>,
    )
    const card = new CardHarness('full')
    const style = getComputedStyle(card.element)
    await the(style.display).should.equal('flex')
    await the(style.flexDirection).should.equal('column')
    await the(style.boxSizing).should.equal('border-box')
    await the(style.overflow).should.equal('hidden')
    // text-sm
    await the(style.fontSize).should.equal('14px')
    // rounded-xl
    await the(style.borderTopLeftRadius).should.equal('14px')
    // ring-1
    await the(style.boxShadow).should.not.equal('none')
    // py-(--card-spacing)
    await the(style.paddingTop).should.equal('16px')
    // none under a footer
    await the(style.paddingBottom).should.equal('0px')

    const header = getComputedStyle(card.header)
    await the(header.display).should.equal('grid')
    // px-(--card-spacing)
    await the(header.paddingLeft).should.equal('16px')
    // gap-1
    await the(header.rowGap).should.equal('4px')
    // @container/card-header
    await the(header.containerType).should.equal('inline-size')
    // an action takes a second column
    await the(header.gridTemplateColumns.split(' ')).should.have.length(2)
    const action = getComputedStyle(card.action)
    await the(action.gridColumnStart).should.equal('2')
    await the(action.gridRowStart).should.equal('1')
    // justify-self-end
    await the(flexAlignment(action.justifySelf)).should.equal('flex-end')
    // font-medium
    await the(getComputedStyle(card.part('title')).fontWeight).should.equal('500')
    // the description is muted
    await the(getComputedStyle(card.part('description')).color).should.not.equal(
      getComputedStyle(card.part('title')).color,
    )

    const footer = getComputedStyle(card.footer)
    await the(footer.display).should.equal('flex')
    await the(footer.alignItems).should.equal('center')
    // border-t
    await the(footer.borderTopWidth).should.equal('1px')
    // p-(--card-spacing)
    await the(footer.paddingTop).should.equal('16px')
    // bg-muted/50
    await the(footer.backgroundColor).should.not.equal(style.backgroundColor)

    const image = new CardHarness('image')
    // an image first goes to the top edge
    await image.styleOf('element', 'padding-top').should.equal('0px')
    // Not named `img`: a binding by that name would turn the template's <img> into a call to it.
    const cover = new FixtureHarness('cover')
    // rounded-t-xl on the image
    await cover.styleOf('element', 'border-top-left-radius').should.equal('14px')
    await cover.styleOf('element', 'display').should.equal('block')
    await a11yAudit()
  })

  test('--card-spacing sets its spacing, and @as and a class go on any part', async function () {
    await render(
      <template>
        <Card @as="section" @name="profile" class="mine" style="--card-spacing: 24px" as |c|>
          <c.Header @as="header">
            <c.Title @as="h2" class="title">Profile</c.Title>
            <c.Description @as="p">Your public profile.</c.Description>
          </c.Header>
          <c.Content @as="article">Content</c.Content>
          <c.Footer @as="footer" aria-label="Actions">Footer</c.Footer>
        </Card>
      </template>,
    )
    const card = new CardHarness('profile')
    await card.tagNameOf().should.equal('section')
    await card.classesOf().should.include('mine')
    await card.classesOf().should.include('jn-card')
    await card.tagNameOf('header').should.equal('header')
    await card.tagNameOf(card.part('title')).should.equal('h2')
    await card.classesOf(card.part('title')).should.include('title')
    await card.classesOf(card.part('title')).should.include('jn-card-title')
    await card.tagNameOf(card.part('description')).should.equal('p')
    await card.tagNameOf('content').should.equal('article')
    await card.tagNameOf('footer').should.equal('footer')
    await card.attributeOf('footer', 'aria-label').should.equal('Actions')
    await card.styleOf('element', 'padding-top').should.equal('24px')
    await card.styleOf('element', 'row-gap').should.equal('24px')
    await card.styleOf('content', 'padding-left').should.equal('24px')
    await card.styleOf('footer', 'padding-top').should.equal('24px')
    // no h2 margin
    await the(getComputedStyle(card.part('title')).marginTop).should.equal('0px')
    await a11yAudit()
  })

  test('keyboard: a card takes no focus; what is inside it keeps its own', async function () {
    await render(
      <template>
        <Card as |c|>
          <c.Header><c.Title>Card</c.Title></c.Header>
          <c.Footer><Button @name="go">Go</Button></c.Footer>
        </Card>
      </template>,
    )
    const card = new CardHarness()
    // not in the tab order
    await the(card.element.tabIndex).should.equal(-1)
    const go = card.find(ButtonHarness, 'go')
    await go.focus()
    await go.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('the part modifiers make your own elements and components its parts', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <Card @name="components" as |c|>
          <c.Header data-case="component">
            <c.Title data-case="component">Title</c.Title>
            <c.Description data-case="component">Description</c.Description>
            <c.Action data-case="component">Action</c.Action>
          </c.Header>
          <c.Content data-case="component">Content</c.Content>
          <c.Footer data-case="component">Footer</c.Footer>
        </Card>
        <Card @name="modifiers" as |c|>
          <div data-case="modifier" {{c.header}}>
            <div data-case="modifier" {{c.title}}>Title</div>
            <div data-case="modifier" {{c.description}}>Description</div>
            <div data-case="modifier" {{c.action}}>Action</div>
          </div>
          <div data-case="modifier" {{c.content}}>Content</div>
          <div data-case="modifier" {{c.footer}}>Footer</div>
        </Card>
        <Card @name="link" as |c|>
          <c.Header>
            <LinkTo @route="index" {{c.title}}>Home</LinkTo>
          </c.Header>
        </Card>
      </template>,
    )
    const components = FixtureHarness.byCase('component').elements
    const modifiers = FixtureHarness.byCase('modifier').elements
    await the(components).should.have.length(6)
    for (const [index, component] of components.entries()) {
      // each part: the same
      await the(rendering(modifiers[index]!)).should.eql(rendering(component))
    }
    const modified = new CardHarness('modifiers')
    // the harness finds them
    await modified.read('title').should.equal('Title')
    // styled as a header
    await modified.styleOf('header', 'display').should.equal('grid')

    const link = new CardHarness('link')
    await link.tagNameOf(link.part('title')).should.equal('a')
    await link.attributeOf(link.part('title'), 'href').should.equal('/')
    await link.classesOf(link.part('title')).should.include('jn-card-title')
    await link.read('title').should.equal('Home')
    await a11yAudit()
  })

  test('RTL: the action sits at the inline end, on the left', async function () {
    await render(
      <template>
        <Card @name="ltr" as |c|>
          <c.Header>
            <c.Title>Login to your account</c.Title>
            <c.Action><Button @variant="link">Sign Up</Button></c.Action>
          </c.Header>
        </Card>
        <DirectionProvider @dir="rtl">
          <Card @name="rtl" as |c|>
            <c.Header>
              <c.Title>تسجيل الدخول إلى حسابك</c.Title>
              <c.Action><Button @variant="link">إنشاء حساب</Button></c.Action>
            </c.Header>
          </Card>
        </DirectionProvider>
      </template>,
    )
    const left = (element: Element) => element.getBoundingClientRect().left
    const ltr = new CardHarness('ltr')
    const rtl = new CardHarness('rtl')
    // left to right, the action is right
    await the(Boolean(left(ltr.action) > left(ltr.part('title')))).should.be.true()
    // right to left, the action is left
    await the(Boolean(left(rtl.action) < left(rtl.part('title')))).should.be.true()
    // The test container is scaled down, so a rendered box is measured against the card's.
    const scale = rtl.element.getBoundingClientRect().width / rtl.element.offsetWidth
    // at the inline end, inside the inset
    await the(Math.round((left(rtl.action) - left(rtl.element)) / scale)).should.equal(16)
    await a11yAudit()
  })

  test('the harness reads a card without parts, and fails clearly', async function (assert) {
    await render(
      <template>
        <Card @name="bare">Just text</Card>
      </template>,
    )
    const bare = new CardHarness('bare')
    // no title
    await bare.read('title').should.equal('')
    await bare.read('description').should.equal('')
    await bare.read('text').should.equal('Just text')
    assert.throws(() => bare.footer, /no "footer" part found in card "bare"/)
    assert.throws(() => new CardHarness('missing').element, /no card "missing" found/)
    await a11yAudit()
  })
})
