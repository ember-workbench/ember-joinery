import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { LinkTo } from '@ember/routing'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Inbox } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Button,
  Icon,
  Item,
  ItemContent,
  ItemGroup,
  ItemMedia,
  ItemSeparator,
  ItemTitle,
  asItem,
  itemAttributes,
  itemClasses,
  type ItemSize,
  type ItemVariant,
} from '@ember-joinery/ember'
import { ButtonHarness, ItemGroupHarness, ItemHarness, tab, the } from '@ember-joinery/test-support'
import { MediaItem } from 'test-app/tests/helpers/harnesses/components/item'

const VARIANTS: ItemVariant[] = ['default', 'outline', 'muted']
const SIZES: ItemSize[] = ['default', 'sm', 'xs']

// A 1×1 grey PNG, so an image renders without the network.
const IMAGE =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=='

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

module('Integration | components | item', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Item as |i|>
          <i.Header>Header</i.Header>
          <i.Media @variant="icon"><Icon @icon={{Inbox}} /></i.Media>
          <i.Content>
            <i.Title>Title</i.Title>
            <i.Description>Description</i.Description>
          </i.Content>
          <i.Actions><Button>Action</Button></i.Actions>
          <i.Footer>Footer</i.Footer>
        </Item>
      </template>,
    )
    const item = new ItemHarness()
    await item.tagNameOf().should.equal('div')
    await item.classesOf().should.include('jn-item')
    // the marker its parts look for
    await item.classesOf().should.include('group/item')
    await item.classesOf().should.include('jn-item-variant-default')
    await item.classesOf().should.include('jn-item-size-default')
    await item.attributeOf('element', 'data-slot').should.equal('item')
    await item.attributeOf('element', 'data-variant').should.equal('default')
    await item.attributeOf('element', 'data-size').should.equal('default')
    await item.classesOf('media').should.include('jn-item-media')
    await item.classesOf('media').should.include('jn-item-media-variant-icon')
    await item.attributeOf('media', 'data-slot').should.equal('item-media')
    await item.attributeOf('media', 'data-variant').should.equal('icon')
    await item.classesOf('content').should.include('jn-item-content')
    await item.attributeOf('content', 'data-slot').should.equal('item-content')
    const title = item.part('title')
    await item.classesOf(title).should.include('jn-item-title')
    await item.attributeOf(title, 'data-slot').should.equal('item-title')
    const description = item.part('description')
    // upstream's description is a p
    await item.tagNameOf(description).should.equal('p')
    await item.classesOf(description).should.include('jn-item-description')
    await item.attributeOf(description, 'data-slot').should.equal('item-description')
    await item.classesOf('actions').should.include('jn-item-actions')
    await item.attributeOf('actions', 'data-slot').should.equal('item-actions')
    await item.classesOf('header').should.include('jn-item-header')
    await item.attributeOf('header', 'data-slot').should.equal('item-header')
    await item.classesOf('footer').should.include('jn-item-footer')
    await item.attributeOf('footer', 'data-slot').should.equal('item-footer')
    await item.read('title').should.equal('Title')
    await item.read('description').should.equal('Description')
    await item.read('mediaVariant').should.equal('icon')
    await item.find(ButtonHarness).read('label').should.equal('Action')
    await a11yAudit()
  })

  test('every variant and size renders its classes, and the style sheet styles each', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Item @variant={{variant}} @name={{variant}} as |i|>
            <i.Content><i.Title>{{variant}}</i.Title></i.Content>
          </Item>
        {{/each}}
        {{#each SIZES as |size|}}
          <Item @size={{size}} @name="size-{{size}}" as |i|>
            <i.Media @variant="icon"><Icon @icon={{Inbox}} /></i.Media>
            <i.Content>
              <i.Title>{{size}}</i.Title>
              <i.Description>Description</i.Description>
            </i.Content>
          </Item>
        {{/each}}
      </template>,
    )
    for (const variant of VARIANTS) {
      const item = new ItemHarness(variant)
      await item.read('variant').should.equal(variant)
      await item.classesOf().should.include(`jn-item-variant-${variant}`)
    }
    const style = (name: string, property: string) =>
      new ItemHarness(name).styleOf('element', property)
    // a border, transparent
    await style('default', 'border-top-width').should.equal('1px')
    await style('default', 'border-top-color').should.equal('rgba(0, 0, 0, 0)')
    // border-border
    await style('outline', 'border-top-color').should.not.equal('rgba(0, 0, 0, 0)')
    // bg-muted/50
    await style('muted', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // rounded-lg
    await style('default', 'border-top-left-radius').should.equal('10px')
    await style('default', 'display').should.equal('flex')
    await style('default', 'flex-wrap').should.equal('wrap')

    for (const size of SIZES) {
      const item = new ItemHarness(`size-${size}`)
      await item.read('size').should.equal(size)
      await item.classesOf().should.include(`jn-item-size-${size}`)
    }
    // px-3
    await style('size-default', 'padding-left').should.equal('12px')
    // py-2.5
    await style('size-default', 'padding-top').should.equal('10px')
    await style('size-sm', 'padding-top').should.equal('10px')
    // px-2.5
    await style('size-xs', 'padding-left').should.equal('10px')
    // py-2
    await style('size-xs', 'padding-top').should.equal('8px')
    // gap-2.5
    await style('size-default', 'column-gap').should.equal('10px')
    // gap-2
    await style('size-xs', 'column-gap').should.equal('8px')

    const xs = new ItemHarness('size-xs')
    // text-xs
    await xs.styleOf(xs.part('description'), 'font-size').should.equal('12px')
    // gap-0 in xs
    await xs.styleOf('content', 'row-gap').should.equal('0px')
    const normal = new ItemHarness('size-default')
    await normal.styleOf(normal.part('description'), 'font-size').should.equal('14px')
    // gap-1
    await normal.styleOf('content', 'row-gap').should.equal('4px')
    // font-medium
    await normal.styleOf(normal.part('title'), 'font-weight').should.equal('500')
    await a11yAudit()
  })

  test('media: an icon at 16px, an image cropped to its size, and aligned with a description', async function () {
    await render(
      <template>
        {{#each SIZES as |size|}}
          <Item @size={{size}} @name={{size}} as |i|>
            <i.Media @variant="image"><img src={{IMAGE}} alt="Cover" /></i.Media>
            <i.Content><i.Title>{{size}}</i.Title></i.Content>
          </Item>
        {{/each}}
        <Item @name="icon" as |i|>
          <i.Media @variant="icon"><Icon @icon={{Inbox}} /></i.Media>
          <i.Content>
            <i.Title>Inbox</i.Title>
            <i.Description>Two lines of text</i.Description>
          </i.Content>
        </Item>
      </template>,
    )
    const expected = { default: 40, sm: 32, xs: 24 }
    for (const size of SIZES) {
      const item = new MediaItem(size)
      // the image of this size
      await the(px(await item.styleOf('media', 'width'))).should.equal(expected[size])
      await item.styleOf('image', 'object-fit').should.equal('cover')
      // size-full
      await the(px(await item.styleOf('image', 'width'))).should.equal(expected[size])
    }
    const icon = new MediaItem('icon')
    await icon.read('mediaVariant').should.equal('icon')
    // size-4
    await icon.styleOf('icon', 'width').should.equal('16px')
    // beside a description, it sits at the top
    await the(flexAlignment(await icon.styleOf('media', 'align-self'))).should.equal('flex-start')
    await a11yAudit()
  })

  test('@as="a" makes it a link, in the tab order, with the link styles', async function () {
    await render(
      <template>
        <Button @name="before">Before</Button>
        <Item @as="a" href="#dashboard" @variant="outline" @name="link" as |i|>
          <i.Content><i.Title>Dashboard</i.Title></i.Content>
        </Item>
      </template>,
    )
    const item = new ItemHarness('link')
    await item.tagNameOf().should.equal('a')
    await item.attributeOf('element', 'href').should.equal('#dashboard')
    await item.read('isLink').should.be.true()
    await item.read('href').should.equal('#dashboard')
    // no underline
    await item.styleOf('element', 'text-decoration-line').should.equal('none')
    // [a]:transition-colors
    await item.styleOf('element', 'transition-property').should.include('color')

    await new ButtonHarness('before').focus()
    await tab()
    // Tab reaches it
    await item.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('the asItem modifier makes any element an item, and follows its arguments', async function () {
    class State {
      @tracked variant: ItemVariant = 'default'
    }
    const state = new State()
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <LinkTo @route="index" class="mine" {{asItem variant=state.variant size="sm" name="home"}}>
          <ItemMedia @variant="icon"><Icon @icon={{Inbox}} /></ItemMedia>
          <ItemContent><ItemTitle>Home</ItemTitle></ItemContent>
        </LinkTo>
      </template>,
    )
    const home = new ItemHarness('home')
    await home.tagNameOf().should.equal('a')
    await home.attributeOf('element', 'href').should.equal('/')
    await home.classesOf().should.include('mine')
    await home.classesOf().should.include('jn-item')
    await home.classesOf().should.include('jn-item-size-sm')
    // the parts it exports work inside it
    await home.read('title').should.equal('Home')
    await home.read('mediaVariant').should.equal('icon')
    await home.styleOf('element', 'display').should.equal('flex')

    state.variant = 'outline'
    await settled()
    // the attributes follow
    await home.read('variant').should.equal('outline')
    await home.classesOf().should.include('jn-item-variant-outline')
    await a11yAudit()
  })

  test('the component and the modifier render the same classes and attributes', async function () {
    const cases = VARIANTS.flatMap(variant => SIZES.map(size => ({ variant, size })))
    await render(
      <template>
        {{#each cases as |c|}}
          <Item @variant={{c.variant}} @size={{c.size}} @name="x" data-case="component" />
          <div data-case="modifier" {{asItem variant=c.variant size=c.size name="x"}}></div>
        {{/each}}
      </template>,
    )
    const items = ItemHarness.findAll('x').map(item => item.element)
    const components = items.filter(element => element.dataset['case'] === 'component')
    const modifiers = items.filter(element => element.dataset['case'] === 'modifier')
    await the(components).should.have.length(cases.length)
    for (const [index, component] of components.entries()) {
      // each pair renders the same
      await the(rendering(component)).should.eql(rendering(modifiers[index]!))
    }
    await the(rendering(components[0]!).classes).should.eql(
      itemClasses({ variant: 'default', size: 'default' }).split(' ').sort(),
    )
    for (const [name, value] of Object.entries(itemAttributes({ name: 'x' }))) {
      // the attribute of the component is the one itemAttributes gives
      await the(components[0]!.getAttribute(name)).should.equal(value ?? null)
    }
    await a11yAudit()
  })

  test('a group is a list with a gap, and its separator is a decorative line', async function () {
    await render(
      <template>
        <ItemGroup @name="people" as |g|>
          {{! eslint-disable-next-line ember/template-require-context-role -- ItemGroup is the list. }}
          <Item role="listitem" @variant="outline" as |i|>
            <i.Content><i.Title>shadcn</i.Title></i.Content>
          </Item>
          <g.Separator />
          {{! eslint-disable-next-line ember/template-require-context-role -- ItemGroup is the list. }}
          <Item role="listitem" @variant="outline" as |i|>
            <i.Content><i.Title>maxleiter</i.Title></i.Content>
          </Item>
          {{! eslint-disable-next-line ember/template-require-context-role -- ItemGroup is the list. }}
          <Item role="listitem" @variant="outline" as |i|>
            <i.Content><i.Title>evilrabbit</i.Title></i.Content>
          </Item>
        </ItemGroup>
        {{! A group of another role: a list may hold only its items, so its separators stay decorative. }}
        <ItemGroup @name="small" role="group" aria-label="Small" as |g|>
          <Item @size="sm" as |i|><i.Content>One</i.Content></Item>
          <g.Separator @decorative={{false}} />
          <Item @size="sm" as |i|><i.Content>Two</i.Content></Item>
        </ItemGroup>
      </template>,
    )
    const people = new ItemGroupHarness('people')
    await people.attributeOf('element', 'role').should.equal('list')
    await people.classesOf().should.include('jn-item-group')
    await people.classesOf().should.include('group/item-group')
    await people.attributeOf('element', 'data-slot').should.equal('item-group')
    await the(people.items.map(item => item.title)).should.eql([
      'shadcn',
      'maxleiter',
      'evilrabbit',
    ])
    await people.styleOf('element', 'flex-direction').should.equal('column')
    // gap-4
    await people.styleOf('element', 'row-gap').should.equal('16px')

    const line = people.separators[0]!
    await people.classesOf(line).should.include('jn-item-separator')
    await people.attributeOf(line, 'data-slot').should.equal('item-separator')
    // decorative, as upstream
    await people.attributeOf(line, 'role').should.equal('none')
    // the primitive's: nothing in it is read
    await people.attributeOf(line, 'aria-hidden').should.equal('true')
    await people.attributeOf(line, 'data-orientation').should.equal('horizontal')
    await people.attributeOf(line, 'aria-orientation').should.be.null()
    // h-px
    await people.styleOf(line, 'height').should.equal('1px')
    // my-2
    await people.styleOf(line, 'margin-top').should.equal('8px')
    // bg-border
    await people.styleOf(line, 'background-color').should.not.equal('rgba(0, 0, 0, 0)')

    const small = new ItemGroupHarness('small')
    // gap-2.5 with sm items
    await small.styleOf('element', 'row-gap').should.equal('10px')
    // your role wins
    await small.attributeOf('element', 'role').should.equal('group')
    await small.attributeOf(small.separators[0]!, 'role').should.equal('separator')
    await small.attributeOf(small.separators[0]!, 'aria-hidden').should.be.null()
    await a11yAudit()
  })

  test('ItemSeparator is exported too, takes @as, and its modifier makes your own element one', async function () {
    await render(
      <template>
        <ItemGroup @name="own" role="group" aria-label="Own" as |g|>
          <Item @size="sm" as |i|><i.Content>One</i.Content></Item>
          <ItemSeparator @as="hr" @decorative={{false}} />
          <Item @size="sm" as |i|><i.Content>Two</i.Content></Item>
          <div {{g.separator orientation="vertical"}}></div>
        </ItemGroup>
      </template>,
    )
    const group = new ItemGroupHarness('own')
    const [hr, own] = group.separators
    await group.tagNameOf(hr!).should.equal('hr')
    await group.classesOf(hr!).should.include('jn-item-separator')
    await group.attributeOf(hr!, 'data-slot').should.equal('item-separator')
    // an <hr> is a separator already
    await group.attributeOf(hr!, 'role').should.be.null()
    await group.attributeOf(hr!, 'aria-hidden').should.be.null()
    // h-px, on an <hr> too
    await group.styleOf(hr!, 'height').should.equal('1px')
    // my-2
    await group.styleOf(hr!, 'margin-top').should.equal('8px')
    await group.classesOf(own!).should.include('jn-item-separator')
    await group.attributeOf(own!, 'data-slot').should.equal('item-separator')
    await group.attributeOf(own!, 'role').should.equal('none')
    await group.attributeOf(own!, 'aria-hidden').should.equal('true')
    await group.attributeOf(own!, 'data-orientation').should.equal('vertical')
    // data-vertical:w-px
    await group.styleOf(own!, 'width').should.equal('1px')
    await a11yAudit()
  })

  test('RTL: media and actions swap sides, and the description starts on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Item @variant="outline" @name="rtl" as |i|>
            <i.Media @variant="icon"><Icon @icon={{Inbox}} /></i.Media>
            <i.Content>
              <i.Title>عنصر أساسي</i.Title>
              <i.Description>عنصر بسيط يحتوي على عنوان ووصف.</i.Description>
            </i.Content>
            <i.Actions><Button @size="sm">إجراء</Button></i.Actions>
          </Item>
        </DirectionProvider>
      </template>,
    )
    const item = new ItemHarness('rtl')
    const media = await item.boxOf('media')
    const actions = await item.boxOf('actions')
    // the media on the right, the actions on the left
    await the(media.left).should.be.above(actions.left)
    // text-start, which is the right
    await item.styleOf(item.part('description'), 'text-align').should.equal('start')
    await a11yAudit()
  })

  test('the harness reads its text, parts and link, and throws for a missing part', async function (assert) {
    await render(
      <template>
        <Item @name="song" as |i|>
          <i.Content>
            <i.Title>Digital Rain</i.Title>
            <i.Description>Cyber Symphony</i.Description>
          </i.Content>
          <i.Content><i.Description>3:30</i.Description></i.Content>
        </Item>
      </template>,
    )
    const song = new ItemHarness('song')
    await song.read('text').should.equal('Digital Rain Cyber Symphony 3:30')
    await song.read('descriptions').should.eql(['Cyber Symphony', '3:30'])
    await song.read('mediaVariant').should.be.null()
    await song.read('isLink').should.be.false()
    await song.read('href').should.be.null()
    assert.throws(() => song.media, /no "media" part found in item "song"/)
    const [, second] = song.parts('content')
    // a second content keeps its width
    await song.styleOf(second!, 'flex-grow').should.equal('0')
    await a11yAudit()
  })
})
