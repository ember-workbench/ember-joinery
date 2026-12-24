import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Sheet, type SheetSide } from '@ember-joinery/ember'
import { ButtonHarness, DialogHarness, tab, the } from '@ember-joinery/test-support'
import { SheetHarness } from 'test-app/tests/helpers/harnesses/components/sheet'

const SIDES: SheetSide[] = ['top', 'right', 'bottom', 'left']

/** Ends the entrance animation, so the sheet is measured where it rests. */
function settle(element: Element | null): void {
  for (const animation of element?.getAnimations() ?? []) animation.finish()
}

module('Integration | components | sheet', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's parts, as sheet-*", async function (assert) {
    await render(
      <template>
        <Sheet @name="profile" as |s|>
          <Button @variant="outline" {{s.trigger}}>Open</Button>
          <s.Content>
            <s.Header>
              <s.Title>Edit profile</s.Title>
              <s.Description>Make changes to your profile here.</s.Description>
            </s.Header>
            <s.Footer>
              <Button @name="save">Save changes</Button>
              <Button @variant="outline" {{s.close}}>Close</Button>
            </s.Footer>
          </s.Content>
        </Sheet>
      </template>,
    )
    const sheet = new SheetHarness('profile')
    await sheet.attributeOf('element', 'data-test-jn').should.equal('sheet')
    await sheet.attributeOf('trigger', 'data-slot').should.equal('sheet-trigger')
    await sheet.open()

    await sheet.classesOf('content').should.include('jn-sheet-content')
    await sheet.attributeOf('content', 'data-slot').should.equal('sheet-content')
    // right by default
    await sheet.attributeOf('content', 'data-side').should.equal('right')
    await sheet.read('side').should.equal('right')
    await sheet.classesOf('overlay').should.include('jn-sheet-overlay')
    await sheet.attributeOf('overlay', 'data-slot').should.equal('sheet-overlay')
    await sheet.classesOf('header').should.include('jn-sheet-header')
    await sheet.classesOf('footer').should.include('jn-sheet-footer')
    await sheet.classesOf('title').should.include('jn-sheet-title')
    await sheet.classesOf('title').should.include('jn-font-heading')
    await sheet.attributeOf('title', 'data-slot').should.equal('sheet-title')
    await sheet.classesOf('description').should.include('jn-sheet-description')
    await sheet.classesOf('closeButton').should.include('jn-sheet-close')
    await sheet.attributeOf('closeButton', 'data-slot').should.equal('sheet-close')
    await sheet.read('label').should.equal('Edit profile')
    await sheet.read('isModal').should.be.true()
    await sheet.find(ButtonHarness, 'save').read('label').should.equal('Save changes')
    assert.throws(
      () => new DialogHarness('profile').element,
      /is a "sheet"; this harness drives "dialog"/,
      'a DialogHarness says it is pointed at a sheet',
    )
    await a11yAudit()
  })

  test('each side puts it against that edge of the screen', async function () {
    await render(
      <template>
        {{#each SIDES as |side|}}
          <Sheet @name={{side}} as |s|>
            <s.Trigger>{{side}}</s.Trigger>
            <s.Content @side={{side}}>
              <s.Header><s.Title>{{side}}</s.Title></s.Header>
            </s.Content>
          </Sheet>
        {{/each}}
      </template>,
    )
    const width = window.innerWidth
    const height = window.innerHeight
    for (const side of SIDES) {
      const sheet = new SheetHarness(side)
      await sheet.open()
      settle(sheet.content)
      const rect = await sheet.boxOf('content')
      await sheet.read('side').should.equal(side)
      if (side === 'right' || side === 'left') {
        // full height
        await the(rect.height).should.equal(height)
        // w-3/4, up to sm:max-w-sm
        await the(rect.width).should.equal(384)
        // against the right edge, or the left edge
        if (side === 'right') await the(rect.right).should.equal(width)
        else await the(rect.left).should.equal(0)
        const inner = side === 'right' ? 'border-left-width' : 'border-right-width'
        // a border on its inner edge
        await sheet.styleOf('content', inner).should.equal('1px')
      } else {
        // full width
        await the(rect.width).should.equal(width)
        // against the top, or the bottom
        if (side === 'top') await the(rect.top).should.equal(0)
        else await the(rect.bottom).should.equal(height)
      }
      await sheet.close()
      await sheet.read('isOpen').should.be.false()
    }
    await a11yAudit()
  })

  test('its style sheet lays it out as a column, without Tailwind', async function () {
    await render(
      <template>
        <Sheet @defaultOpen={{true}} as |s|>
          <s.Content>
            <s.Header>
              <s.Title>Title</s.Title>
              <s.Description>Description</s.Description>
            </s.Header>
            <s.Footer><Button>Save</Button></s.Footer>
          </s.Content>
        </Sheet>
      </template>,
    )
    const sheet = new SheetHarness()
    settle(sheet.content)
    await sheet.styleOf('content', 'position').should.equal('fixed')
    await sheet.styleOf('content', 'display').should.equal('flex')
    await sheet.styleOf('content', 'flex-direction').should.equal('column')
    // gap-4
    await sheet.styleOf('content', 'gap').should.equal('16px')
    // shadow-lg
    await sheet.styleOf('content', 'box-shadow').should.not.equal('none')
    // p-4
    await sheet.styleOf('header', 'padding-top').should.equal('16px')
    await sheet.styleOf('header', 'display').should.equal('flex')
    const footer = await sheet.boxOf('footer')
    // mt-auto: the footer sits at the bottom
    await the(Math.round(footer.bottom)).should.equal(window.innerHeight)
    // top-3
    await sheet.styleOf('closeButton', 'top').should.equal('12px')
    // end-3
    await sheet.styleOf('closeButton', 'right').should.equal('12px')
    await sheet.styleOf('title', 'font-size').should.equal('16px')
    await a11yAudit()
  })

  test('keyboard and focus, and @showCloseButton', async function () {
    await render(
      <template>
        <Sheet as |s|>
          <Button @variant="outline" {{s.trigger}}>Open Sheet</Button>
          <s.Content @showCloseButton={{false}}>
            <s.Header>
              <s.Title>No Close Button</s.Title>
              <s.Description>Click outside to close.</s.Description>
            </s.Header>
            <s.Footer>
              <Button @name="first">First</Button>
              <Button @name="second">Second</Button>
            </s.Footer>
          </s.Content>
        </Sheet>
      </template>,
    )
    const sheet = new SheetHarness()
    await sheet.open()
    await sheet.read('closeButton').should.be.null()
    await sheet.find(ButtonHarness, 'first').read('isFocused').should.be.true()
    await tab()
    await tab()
    // Tab goes round inside
    await sheet.find(ButtonHarness, 'first').read('isFocused').should.be.true()
    await sheet.pressOutside()
    // a press outside closes it
    await sheet.read('isOpen').should.be.false()
    await sheet.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('RTL: a left sheet stays on the left, its close button at its start', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Sheet @defaultOpen={{true}} as |s|>
            <s.Content @side="left">
              <s.Header><s.Title>تعديل الملف الشخصي</s.Title></s.Header>
            </s.Content>
          </Sheet>
        </DirectionProvider>
      </template>,
    )
    const sheet = new SheetHarness()
    settle(sheet.content)
    // the side is physical
    await the((await sheet.boxOf('content')).left).should.equal(0)
    // end-3, on the left
    await sheet.styleOf('closeButton', 'left').should.equal('12px')
    // border-e: its inline end, as upstream's right-to-left build has it
    await sheet.styleOf('content', 'border-left-width').should.equal('1px')
    await a11yAudit()
  })
})
