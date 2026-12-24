import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Drawer, type DrawerDirection } from '@ember-joinery/ember'
import { ButtonHarness, DialogHarness, tab, the } from '@ember-joinery/test-support'
import { SlottedDrawerHarness } from 'test-app/tests/helpers/harnesses/components/drawer'

const DIRECTIONS: DrawerDirection[] = ['top', 'right', 'bottom', 'left']
const SNAP_POINTS = [0.5, 1]

module('Integration | components | drawer', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's parts, as drawer-*", async function (assert) {
    await render(
      <template>
        <Drawer @name="goal" as |d|>
          <Button @variant="outline" {{d.trigger}}>Open Drawer</Button>
          <d.Content>
            <d.Header>
              <d.Title>Move Goal</d.Title>
              <d.Description>Set your daily activity goal.</d.Description>
            </d.Header>
            <d.Footer>
              <Button @name="submit">Submit</Button>
              <Button @variant="outline" {{d.close}}>Cancel</Button>
            </d.Footer>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new SlottedDrawerHarness('goal')
    await drawer.attributeOf('element', 'data-test-jn').should.equal('drawer')
    await drawer.attributeOf('trigger', 'data-slot').should.equal('drawer-trigger')
    await new ButtonHarness({ within: drawer }).read('text').should.equal('Open Drawer')
    await drawer.open()

    await drawer.classesOf('content').should.include('jn-drawer-content')
    await drawer.classesOf('content').should.include('group/drawer-content')
    await drawer.attributeOf('content', 'data-slot').should.equal('drawer-content')
    await drawer.attributeOf('content', 'data-vaul-drawer-direction').should.equal('bottom')
    await drawer.read('direction').should.equal('bottom')
    await drawer.classesOf('overlay').should.include('jn-drawer-overlay')
    await drawer.attributeOf('overlay', 'data-slot').should.equal('drawer-overlay')
    await drawer.classesOf('handle').should.include('jn-drawer-handle')
    // the handle comes first
    await the(drawer.content!.firstElementChild).should.equal(drawer.handle)
    await drawer.classesOf('header').should.include('jn-drawer-header')
    await drawer.classesOf('footer').should.include('jn-drawer-footer')
    await drawer.classesOf('title').should.include('jn-drawer-title')
    await drawer.classesOf('title').should.include('jn-font-heading')
    await drawer.attributeOf('title', 'data-slot').should.equal('drawer-title')
    await drawer.classesOf('description').should.include('jn-drawer-description')
    await drawer.attributeOf('description', 'data-slot').should.equal('drawer-description')
    // no close button in the corner, as upstream
    await drawer.read('closeButton').should.be.null()
    await drawer.read('label').should.equal('Move Goal')
    await drawer.read('isModal').should.be.true()
    await drawer.find(ButtonHarness, 'submit').read('label').should.equal('Submit')
    assert.throws(
      () => new DialogHarness('goal').element,
      /is a "drawer"; this harness drives "dialog"/,
    )
    await a11yAudit()
  })

  test('its style sheet and vaul’s lay it out and slide it, without Tailwind', async function () {
    await render(
      <template>
        <Drawer @defaultOpen={{true}} as |d|>
          <d.Content>
            <d.Header>
              <d.Title>Title</d.Title>
              <d.Description>Description</d.Description>
            </d.Header>
            <d.Footer><Button>Submit</Button></d.Footer>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new SlottedDrawerHarness()
    drawer.finishAnimations()
    const content = drawer.content!
    const style = getComputedStyle(content)
    await the(style.position).should.equal('fixed')
    await the(style.display).should.equal('flex')
    await the(style.flexDirection).should.equal('column')
    // border-t
    await the(style.borderTopWidth).should.equal('1px')
    // rounded-t-xl
    await the(style.borderTopLeftRadius).should.equal(style.borderTopRightRadius)
    await the(style.borderTopLeftRadius).should.not.equal('0px')
    await the(style.borderBottomLeftRadius).should.equal('0px')
    // vaul's: the drawer takes the finger
    await the(style.touchAction).should.equal('none')
    // vaul's transition
    await the(style.transitionDuration.includes('0.5s')).should.be.true()
    const rect = content.getBoundingClientRect()
    // against the bottom
    await the(Math.round(rect.bottom)).should.equal(window.innerHeight)
    // full width
    await the(Math.round(rect.width)).should.equal(window.innerWidth)
    // max-h-[80vh]
    await the(rect.height <= window.innerHeight * 0.8 + 1).should.be.true()

    const handle = getComputedStyle(drawer.handle!)
    // the handle shows, on a bottom drawer
    await the(handle.display).should.equal('block')
    await the(handle.width).should.equal('100px')
    await the(handle.height).should.equal('4px')
    const header = getComputedStyle(drawer.header!)
    // centred, on a bottom drawer
    await the(header.textAlign).should.equal('center')
    // p-4
    await the(header.paddingTop).should.equal('16px')
    const footer = getComputedStyle(drawer.footer!)
    await the(footer.flexDirection).should.equal('column')
    // gap-2
    await the(footer.gap).should.equal('8px')
    // text-base
    await the(getComputedStyle(drawer.title!).fontSize).should.equal('16px')
    // text-sm
    await the(getComputedStyle(drawer.description!).fontSize).should.equal('14px')
    const overlay = getComputedStyle(drawer.overlay!)
    await the(overlay.position).should.equal('fixed')
    await the(overlay.top).should.equal('0px')
    // bg-black/10
    await the(overlay.backgroundColor).should.not.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })

  test('each direction puts it against that edge, with its border and corners inside', async function () {
    await render(
      <template>
        {{#each DIRECTIONS as |direction|}}
          <Drawer @name={{direction}} @direction={{direction}} as |d|>
            <d.Trigger>{{direction}}</d.Trigger>
            <d.Content>
              <d.Header><d.Title>{{direction}}</d.Title></d.Header>
            </d.Content>
          </Drawer>
        {{/each}}
      </template>,
    )
    const width = window.innerWidth
    const height = window.innerHeight
    for (const direction of DIRECTIONS) {
      const drawer = new SlottedDrawerHarness(direction)
      await drawer.open()
      // ${direction}: slides in from its edge
      await drawer
        .styleOf('content', 'animation-name')
        .should.equal(`slideFrom${direction[0]!.toUpperCase()}${direction.slice(1)}`)
      drawer.finishAnimations()
      const rect = drawer.content!.getBoundingClientRect()
      const style = getComputedStyle(drawer.content!)
      const handle = getComputedStyle(drawer.handle!).display
      // ${direction}: handle
      await the(handle).should.equal(direction === 'bottom' ? 'block' : 'none')
      if (direction === 'left' || direction === 'right') {
        // ${direction}: full height
        await the(Math.round(rect.height)).should.equal(height)
        // ${direction}: w-3/4, up to sm:max-w-sm
        await the(Math.round(rect.width)).should.equal(384)
        if (direction === 'right') await the(Math.round(rect.right)).should.equal(width)
        else await the(rect.left).should.equal(0)
        const inner = direction === 'right' ? style.borderLeftWidth : style.borderRightWidth
        // ${direction}: a border on its inner edge
        await the(inner).should.equal('1px')
      } else {
        // ${direction}: full width
        await the(Math.round(rect.width)).should.equal(width)
        if (direction === 'top') {
          await the(rect.top).should.equal(0)
          await the(style.borderBottomWidth).should.equal('1px')
        } else {
          await the(Math.round(rect.bottom)).should.equal(height)
        }
        const header = drawer.header!
        // ${direction}: centred
        await the(getComputedStyle(header).textAlign).should.equal('center')
      }
      await drawer.close()
      await drawer.read('isOpen').should.be.false()
    }
    await a11yAudit()
  })

  test('keyboard and focus: in to the drawer, round inside, out with Escape', async function () {
    await render(
      <template>
        <Drawer as |d|>
          <Button @variant="outline" {{d.trigger}}>Open Drawer</Button>
          <d.Content>
            <d.Header><d.Title>Move Goal</d.Title></d.Header>
            <d.Footer>
              <Button @name="submit">Submit</Button>
              <Button @name="cancel" @variant="outline" {{d.close}}>Cancel</Button>
            </d.Footer>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new SlottedDrawerHarness()
    // a native button: Enter and Space press it
    await drawer.tagNameOf('trigger').should.equal('button')
    await drawer.open()
    await drawer.read('isOpen').should.be.true()
    // focus is on the drawer
    await drawer.isFocusedAt('content').should.be.true()
    await tab()
    await drawer.find(ButtonHarness, 'submit').read('isFocused').should.be.true()
    await tab()
    await drawer.find(ButtonHarness, 'cancel').read('isFocused').should.be.true()
    await tab()
    // Tab goes round inside
    await drawer.find(ButtonHarness, 'submit').read('isFocused').should.be.true()
    await drawer.pressEscape()
    // Escape closes it
    await drawer.read('isOpen').should.be.false()
    // back on the trigger
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('a drag down past a quarter closes it, as the user expects of a sheet on a phone', async function () {
    await render(
      <template>
        <Drawer as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content>
            <d.Header><d.Title>Drag</d.Title></d.Header>
            <d.Footer><Button>Submit</Button></d.Footer>
          </d.Content>
        </Drawer>
      </template>,
    )
    const drawer = new SlottedDrawerHarness()
    await drawer.open()
    await drawer.afterOpening()
    const height = drawer.content!.getBoundingClientRect().height
    await drawer.drag(height * 0.15)
    // a little: it springs back
    await drawer.read('isOpen').should.be.true()
    await drawer.drag(height * 0.5)
    // half of it: it closes
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('RTL: a left drawer is at the inline start, on the right, its border inside', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Drawer @direction="left" @defaultOpen={{true}} as |d|>
            <d.Content>
              <d.Header>
                <d.Title>نقل الهدف</d.Title>
                <d.Description>حدد هدف نشاطك اليومي.</d.Description>
              </d.Header>
            </d.Content>
          </Drawer>
        </DirectionProvider>
      </template>,
    )
    const drawer = new SlottedDrawerHarness()
    drawer.finishAnimations()
    const rect = drawer.content!.getBoundingClientRect()
    // start-0: on the right
    await the(Math.round(rect.right)).should.equal(window.innerWidth)
    await drawer.read('side').should.equal('right')
    // border-e: its inline end, as upstream's right-to-left build has it
    await the(getComputedStyle(drawer.content!).borderLeftWidth).should.equal('1px')
    const header = drawer.header!
    await the(getComputedStyle(header).textAlign).should.equal('start')
    await the(getComputedStyle(header).direction).should.equal('rtl')
    await a11yAudit()
  })

  test('RTL: it slides in and out from the edge it is on', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Drawer @direction="right" as |d|>
            <d.Trigger>فتح</d.Trigger>
            <d.Content><d.Header><d.Title>الدرج</d.Title></d.Header></d.Content>
          </Drawer>
        </DirectionProvider>
      </template>,
    )
    const drawer = new SlottedDrawerHarness()
    await drawer.open()
    await drawer.styleOf('content', 'animation-name').should.equal('slideFromLeft')
    drawer.finishAnimations()
    // end-0: on the left
    await the(drawer.content!.getBoundingClientRect().left).should.equal(0)
    await a11yAudit()
  })

  test('snap points, and a nested drawer, through the styled one', async function () {
    await render(
      <template>
        <Drawer @name="outer" @snapPoints={{SNAP_POINTS}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content class="h-full">
            <d.Header><d.Title>Outer</d.Title></d.Header>
            <d.Nested @name="inner" as |n|>
              <Button {{n.trigger}}>More</Button>
              <n.Content><n.Header><n.Title>Inner</n.Title></n.Header></n.Content>
            </d.Nested>
          </d.Content>
        </Drawer>
      </template>,
    )
    const outer = new SlottedDrawerHarness('outer')
    await outer.open()
    await outer.read('activeSnapPoint').should.equal('0.5')
    await outer.attributeOf('content', 'data-vaul-snap-points').should.equal('true')
    const inner = new SlottedDrawerHarness('inner')
    await inner.open()
    await inner.read('isOpen').should.be.true()
    // styled as the outer one
    await inner.classesOf('content').should.include('jn-drawer-content')
    // the outer one steps back
    await the(outer.content!.style.transform.startsWith('scale(')).should.be.true()
    await inner.pressEscape()
    await inner.read('isOpen').should.be.false()
    await outer.read('isOpen').should.be.true()
    await a11yAudit()
  })
})
