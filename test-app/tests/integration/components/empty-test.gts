import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FolderCode } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Empty, Icon, type EmptyMediaVariant } from '@ember-joinery/ember'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { EmptyState } from 'test-app/tests/helpers/harnesses/components/empty'

const VARIANTS: EmptyMediaVariant[] = ['default', 'icon']

module('Integration | components | empty', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Empty as |e|>
          <e.Header>
            <e.Media @variant="icon"><Icon @icon={{FolderCode}} /></e.Media>
            <e.Title>No data</e.Title>
            <e.Description>No data found</e.Description>
          </e.Header>
          <e.Content><Button>Add data</Button></e.Content>
        </Empty>
      </template>,
    )
    const empty = new EmptyState()

    await empty.tagNameOf('element').should.equal('div')
    await empty.classesOf('element').should.include('jn-empty')
    await empty.attributeOf('element', 'data-slot').should.equal('empty')
    await empty.attributeOf('element', 'data-test-jn').should.equal('empty')
    await empty.classesOf('header').should.include('jn-empty-header')
    await empty.attributeOf('header', 'data-slot').should.equal('empty-header')
    await empty.classesOf('media').should.include('jn-empty-media')
    await empty.classesOf('media').should.include('jn-empty-media-icon')
    // upstream's slot for the media
    await empty.attributeOf('media', 'data-slot').should.equal('empty-icon')
    await empty.attributeOf('media', 'data-variant').should.equal('icon')
    await empty.classesOf('titlePart').should.include('jn-empty-title')
    await empty.classesOf('titlePart').should.include('jn-font-heading')
    await empty.attributeOf('titlePart', 'data-slot').should.equal('empty-title')
    await empty.classesOf('descriptionPart').should.include('jn-empty-description')
    await empty.attributeOf('descriptionPart', 'data-slot').should.equal('empty-description')
    await empty.classesOf('content').should.include('jn-empty-content')
    await empty.attributeOf('content', 'data-slot').should.equal('empty-content')
    await empty.read('title').should.equal('No data')
    await empty.read('description').should.equal('No data found')
    await empty.read('mediaVariant').should.equal('icon')
    await empty.find(ButtonHarness).read('label').should.equal('Add data')
    await a11yAudit()
  })

  test('every media variant renders its class and data attribute', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Empty @name={{variant}} as |e|>
            <e.Header>
              <e.Media @variant={{variant}}><Icon @icon={{FolderCode}} /></e.Media>
              <e.Title>{{variant}}</e.Title>
            </e.Header>
          </Empty>
        {{/each}}
        <Empty @name="unset" as |e|><e.Media>Media</e.Media></Empty>
      </template>,
    )
    for (const variant of VARIANTS) {
      const empty = new EmptyState(variant)
      await empty.read('mediaVariant').should.equal(variant)
      await empty.classesOf('media').should.include(`jn-empty-media-${variant}`)
    }
    // upstream's default
    await new EmptyState('unset').read('mediaVariant').should.equal('default')
    await a11yAudit()
  })

  test('its style sheet centres it and sizes its media, without Tailwind', async function () {
    await render(
      <template>
        <div style="display: flex; width: 640px; height: 400px">
          <Empty @name="state" as |e|>
            <e.Header>
              <e.Media @variant="icon"><Icon @icon={{FolderCode}} /></e.Media>
              <e.Title>No Projects Yet</e.Title>
              <e.Description>You haven't created any projects yet.</e.Description>
            </e.Header>
            <e.Content><Button>Create Project</Button></e.Content>
          </Empty>
        </div>
      </template>,
    )
    const empty = new EmptyState('state')
    await empty.styleOf('element', 'display').should.equal('flex')
    await empty.styleOf('element', 'flex-direction').should.equal('column')
    await empty.styleOf('element', 'align-items').should.equal('center')
    await empty.styleOf('element', 'justify-content').should.equal('center')
    await empty.styleOf('element', 'text-align').should.equal('center')
    // flex-1 fills its container
    await empty.styleOf('element', 'flex-grow').should.equal('1')
    // gap-4
    await empty.styleOf('element', 'row-gap').should.equal('16px')
    // p-6
    await empty.styleOf('element', 'padding-top').should.equal('24px')
    // rounded-xl
    await empty.styleOf('element', 'border-top-left-radius').should.equal('14px')
    // border-dashed, for a border class to show
    await empty.styleOf('element', 'border-top-style').should.equal('dashed')
    // but no border of its own
    await empty.styleOf('element', 'border-top-width').should.equal('0px')
    // it fills the height
    await the(empty.element.offsetHeight).should.equal(400)

    // max-w-sm
    await empty.styleOf('header', 'max-width').should.equal('384px')
    // gap-2
    await empty.styleOf('header', 'row-gap').should.equal('8px')

    // size-8
    await empty.styleOf('media', 'width').should.equal('32px')
    await empty.styleOf('media', 'height').should.equal('32px')
    // mb-2
    await empty.styleOf('media', 'margin-bottom').should.equal('8px')
    // rounded-lg
    await empty.styleOf('media', 'border-top-left-radius').should.equal('10px')
    // bg-muted
    await empty.styleOf('media', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    await empty.styleOf('mediaSvg', 'width').should.equal('16px')

    // text-sm
    await empty.styleOf('titlePart', 'font-size').should.equal('14px')
    // font-medium
    await empty.styleOf('titlePart', 'font-weight').should.equal('500')
    // text-sm/relaxed
    await empty.styleOf('descriptionPart', 'line-height').should.equal('22.75px')
    // muted
    await empty
      .styleOf('descriptionPart', 'color')
      .should.not.equal(await empty.styleOf('titlePart', 'color'))

    await empty.styleOf('content', 'max-width').should.equal('384px')
    // gap-2.5
    await empty.styleOf('content', 'row-gap').should.equal('10px')
    await a11yAudit()
  })

  test('@as and a class go on any part, and a description link is underlined', async function () {
    await render(
      <template>
        <Empty @as="section" @name="search" class="mine" as |e|>
          <e.Header @as="header">
            <e.Title @as="h2">404 - Not Found</e.Title>
            <e.Description @as="p" class="hint">
              Need help?
              <a href="#">Contact support</a>
            </e.Description>
          </e.Header>
          <e.Content @as="footer">Content</e.Content>
        </Empty>
      </template>,
    )
    const empty = new EmptyState('search')
    await empty.tagNameOf('element').should.equal('section')
    await empty.classesOf('element').should.include('mine')
    await empty.classesOf('element').should.include('jn-empty')
    await empty.tagNameOf('header').should.equal('header')
    await empty.tagNameOf('titlePart').should.equal('h2')
    await empty.tagNameOf('descriptionPart').should.equal('p')
    await empty.classesOf('descriptionPart').should.include('hint')
    await empty.tagNameOf('content').should.equal('footer')
    await empty.styleOf('titlePart', 'margin-top').should.equal('0px')
    // [&>a]:underline
    await empty.styleOf('descriptionLink', 'text-decoration-line').should.equal('underline')
    await a11yAudit()
  })

  test('keyboard: an empty state takes no focus; its content keeps its own', async function () {
    await render(
      <template>
        <Empty as |e|>
          <e.Header><e.Title>No Notifications</e.Title></e.Header>
          <e.Content><Button @name="refresh">Refresh</Button></e.Content>
        </Empty>
      </template>,
    )
    const empty = new EmptyState()
    // not in the tab order
    await the(empty.element.tabIndex).should.equal(-1)
    const refresh = empty.find(ButtonHarness, 'refresh')
    await refresh.focus()
    await refresh.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('the part modifiers make your own elements its parts, and follow the media variant', async function () {
    class State {
      @tracked variant: EmptyMediaVariant = 'default'
    }
    const state = new State()
    await render(
      <template>
        <Empty @name="components" as |e|>
          <e.Header data-case="component">
            <e.Media data-case="component" @variant="icon">Media</e.Media>
            <e.Title data-case="component">Title</e.Title>
            <e.Description data-case="component">Description</e.Description>
          </e.Header>
          <e.Content data-case="component">Content</e.Content>
        </Empty>
        <Empty @name="modifiers" as |e|>
          <div data-case="modifier" {{e.header}}>
            <div data-case="modifier" {{e.media variant="icon"}}>Media</div>
            <div data-case="modifier" {{e.title}}>Title</div>
            <div data-case="modifier" {{e.description}}>Description</div>
          </div>
          <div data-case="modifier" {{e.content}}>Content</div>
        </Empty>
        <Empty @name="tracked" as |e|>
          <span {{e.media variant=state.variant}}>Media</span>
        </Empty>
      </template>,
    )
    const components = FixtureHarness.byCase('component').elements
    const modifiers = FixtureHarness.byCase('modifier').elements
    await the(components).should.have.length(5)
    for (const [index, component] of components.entries()) {
      // each part: the same
      await the(rendering(modifiers[index]!)).should.eql(rendering(component))
    }

    const tracking = new EmptyState('tracked')
    await tracking.read('mediaVariant').should.equal('default')
    await tracking.classesOf('media').should.include('jn-empty-media-default')
    state.variant = 'icon'
    await settled()
    // the variant follows
    await tracking.read('mediaVariant').should.equal('icon')
    await tracking.classesOf('media').should.include('jn-empty-media-icon')
    await tracking.classesOf('media').should.not.include('jn-empty-media-default')
    await a11yAudit()
  })

  test('RTL: it stays centred, and a row of buttons runs right to left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Empty @name="rtl" as |e|>
            <e.Header>
              <e.Title>لا توجد مشاريع بعد</e.Title>
              <e.Description>ابدأ بإنشاء مشروعك الأول.</e.Description>
            </e.Header>
            <e.Content style="flex-direction: row">
              <Button @name="create">إنشاء مشروع</Button>
              <Button @name="import" @variant="outline">استيراد مشروع</Button>
            </e.Content>
          </Empty>
        </DirectionProvider>
      </template>,
    )
    const empty = new EmptyState('rtl')
    const centre = async (element: Element) => {
      const box = await empty.boxOf(element)
      return Math.round(box.left + box.width / 2)
    }
    // the header is centred
    await the(await centre(empty.header)).should.equal(await centre(empty.element))
    await empty.styleOf('descriptionPart', 'text-align').should.equal('center')
    const create = await empty.find(ButtonHarness, 'create').boxOf()
    const imported = await empty.find(ButtonHarness, 'import').boxOf()
    // the first button is on the right
    await the(create.left).should.be.above(imported.left)
    await a11yAudit()
  })

  test('the harness reads every description, and an empty state without parts', async function (assert) {
    await render(
      <template>
        <Empty @name="two" as |e|>
          <e.Header>
            <e.Title>404 - Not Found</e.Title>
            <e.Description>The page you're looking for doesn't exist.</e.Description>
          </e.Header>
          <e.Content>
            <e.Description>Need help?</e.Description>
          </e.Content>
        </Empty>
        <Empty @name="bare">Nothing here</Empty>
      </template>,
    )
    const two = new EmptyState('two')
    await two
      .read('descriptions')
      .should.eql(["The page you're looking for doesn't exist.", 'Need help?'])
    // the first
    await two.read('description').should.equal("The page you're looking for doesn't exist.")
    // no media
    await two.read('mediaVariant').should.be.null()
    const bare = new EmptyState('bare')
    await bare.read('title').should.equal('')
    await bare.read('text').should.equal('Nothing here')
    assert.throws(() => bare.content, /no "content" part found in empty "bare"/)
    await a11yAudit()
  })
})
