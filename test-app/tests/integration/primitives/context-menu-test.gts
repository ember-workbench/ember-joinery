import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { fn } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ContextMenu } from '@ember-joinery/primitives/context-menu'
import { isScrollLocked } from '@ember-joinery/primitives/scroll-lock'
import {
  ContextMenuHarness,
  pressKey,
  setupAnchorFallback,
  the,
  type TestHooks,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { RawContextMenuHarness } from 'test-app/tests/helpers/harnesses/primitives/context-menu'

const Styles = <template>
  <style>
    .cm-area {
      position: fixed;
      top: 100px;
      left: 100px;
      display: block;
      width: 300px;
      height: 150px;
    }
    .cm-content {
      width: 160px;
      margin: 0;
      padding: 0;
      border: 0;
      overflow: visible;
    }
    .cm-content [role^="menuitem"] {
      height: 24px;
    }
  </style>
</template>

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** Checks that `actual` is `expected`, give or take 1px. */
async function near(actual: number, expected: number) {
  await the(Math.abs(actual - expected)).should.not.be.above(1)
}

class State {
  @tracked checked = true
  changes: unknown[] = []
  selected: string[] = []
  onOpenChange = (open: boolean) => this.changes.push(open)
  setChecked = (checked: boolean) => (this.checked = checked)
  select = (name: string) => this.selected.push(name)
}

function placementTests(hooks: TestHooks) {
  void hooks

  test('it opens where the pointer is: to its right, level with it, 2px off', async function () {
    await render(
      <template>
        <Styles />
        <ContextMenu as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content class="cm-content">
            <c.Item>Back</c.Item>
            <c.Item>Reload</c.Item>
          </c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await menu.open({ x: 150, y: 120 })
    const content = await menu.boxOf('content')
    // its start 2px right of the pointer
    await near(content.left, 152)
    // its top level with the pointer
    await near(content.top, 120)
    await menu.read('side').should.equal('right')
    await menu.read('align').should.equal('start')

    await menu.open({ x: 250, y: 200 })
    await menu.read('isOpen').should.be.true()
    // a right click while open moves it
    await near((await menu.boxOf('content')).left, 252)
    // down too
    await near((await menu.boxOf('content')).top, 200)
    await a11yAudit()
  })
}

module('Integration | primitives | context-menu', function (hooks) {
  setupRenderingTest(hooks)

  placementTests(hooks)

  test('a right click opens it in place of the browser’s menu, with focus on the menu', async function () {
    const state = new State()
    await render(
      <template>
        <Styles />
        <ContextMenu @name="page" @onOpenChange={{state.onOpenChange}} as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content class="cm-content">
            <c.Group>
              <c.Item>Back</c.Item>
              <c.Item @disabled={{true}}>Forward</c.Item>
              <c.Item @onSelect={{fn state.select "reload"}}>Reload</c.Item>
            </c.Group>
          </c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new RawContextMenuHarness('page')
    await menu.tagNameOf('trigger').should.equal('span')
    await menu.attributeOf('trigger', 'data-state').should.equal('closed')
    await menu.read('content').should.be.null()

    const contextmenu = await menu.rightClick()
    // the browser’s own menu doesn’t show
    await the(contextmenu.defaultPrevented).should.be.true()
    await menu.read('isOpen').should.be.true()
    // in the top layer
    await menu.read('isShown').should.be.true()
    await the(state.changes).should.eql([true])
    await menu.attributeOf('trigger', 'data-state').should.equal('open')
    await menu.attributeOf('content', 'role').should.equal('menu')
    await menu.attributeOf('content', 'data-state').should.equal('open')
    // nothing names it, as in Radix
    await menu.attributeOf('content', 'aria-labelledby').should.be.null()
    await menu.isFocusedAt('content').should.be.true()
    await menu.read('items').should.eql(['Back', 'Forward', 'Reload'])
    await menu.read('isDisabled', 'Forward').should.be.true()
    await a11yAudit()

    await pressKey('ArrowDown')
    await menu.read('highlighted').should.equal('Back')
    await pressKey('ArrowDown')
    // past the disabled item
    await menu.read('highlighted').should.equal('Reload')
    await pressKey('Enter')
    await the(state.selected).should.eql(['reload'])
    await menu.read('isOpen').should.be.false()
    await the(state.changes).should.eql([true, false])
    await a11yAudit()
  })

  test('Escape closes it, and focus goes back where it was', async function () {
    await render(
      <template>
        <Styles />
        <button type="button" class="before" data-test-before>Before</button>
        <ContextMenu as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content class="cm-content"><c.Item>Back</c.Item></c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await fixture('before').locate().focus()
    await menu.open()
    await menu.read('isOpen').should.be.true()
    await menu.pressEscape()
    await menu.read('isOpen').should.be.false()
    await fixture('before').isFocusedAt().should.be.true()
    await menu.open()
    await menu.select('Back')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a long press by touch or pen opens it; moving first, or a mouse, doesn’t', async function () {
    await render(
      <template>
        <Styles />
        <ContextMenu as |c|>
          <c.Trigger class="cm-area">Long press here</c.Trigger>
          <c.Content class="cm-content"><c.Item>Back</c.Item></c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new RawContextMenuHarness()
    await menu.longPress({ x: 160, y: 140 })
    // a touch held for 700ms
    await menu.read('isOpen').should.be.true()
    // at the touch
    await near((await menu.boxOf('content')).left, 162)
    await menu.pressEscape()
    await menu.longPress(undefined, { pointerType: 'pen' })
    // a pen
    await menu.read('isOpen').should.be.true()
    await menu.pressEscape()

    await menu.pointer('touch', 'pointerdown', 'pointermove')
    // a touch that moves is a scroll
    await menu.read('isOpen').should.be.false()
    await menu.pointer('mouse', 'pointerdown')
    // a mouse held down opens nothing
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a disabled trigger leaves the browser’s menu alone', async function () {
    await render(
      <template>
        <Styles />
        <ContextMenu as |c|>
          <c.Trigger class="cm-area" @disabled={{true}}>Right click here</c.Trigger>
          <c.Content class="cm-content"><c.Item>Back</c.Item></c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new RawContextMenuHarness()
    await menu.attributeOf('trigger', 'data-disabled').should.not.be.null()
    const contextmenu = await menu.rightClick()
    await the(contextmenu.defaultPrevented).should.be.false()
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('modal (the default) or not, as a dropdown menu', async function () {
    await render(
      <template>
        <Styles />
        <p class="page" data-test-page>The page</p>
        <ContextMenu as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content class="cm-content"><c.Item>Back</c.Item></c.Content>
        </ContextMenu>
        <ContextMenu @name="plain" @modal={{false}} as |c|>
          <c.Trigger class="cm-area" style="top: 300px">Or here</c.Trigger>
          <c.Content class="cm-content"><c.Item>Back</c.Item></c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await menu.open()
    await the(document.body.style.pointerEvents).should.equal('none')
    await the(isScrollLocked()).should.be.true()
    await fixture('page').attributeOf('element', 'inert').should.not.be.null()
    await menu.pressEscape()
    const plain = new ContextMenuHarness('plain')
    await plain.open()
    await the(document.body.style.pointerEvents).should.equal('')
    await the(isScrollLocked()).should.be.false()
    await fixture('page').attributeOf('element', 'inert').should.be.null()
    await plain.pressOutside()
    await plain.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('its checkbox items, radio items and submenus work as a dropdown menu’s', async function () {
    const state = new State()
    await render(
      <template>
        <Styles />
        <ContextMenu as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content class="cm-content">
            <c.Sub as |s|>
              <s.Trigger>More Tools</s.Trigger>
              <s.Content class="cm-content"><c.Item>Save Page...</c.Item></s.Content>
            </c.Sub>
            <c.Separator />
            <c.CheckboxItem @checked={{state.checked}} @onCheckedChange={{state.setChecked}}>
              Show Bookmarks
            </c.CheckboxItem>
            <c.RadioGroup @value="pedro" as |g|>
              <c.Label>People</c.Label>
              <g.Item @value="pedro">Pedro Duarte</g.Item>
              <g.Item @value="colm">Colm Tuite</g.Item>
            </c.RadioGroup>
          </c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await menu.open()
    await menu
      .read('items')
      .should.eql(['More Tools', 'Show Bookmarks', 'Pedro Duarte', 'Colm Tuite'])
    await menu.read('labels').should.eql(['People'])
    await menu.read('isChecked', 'Show Bookmarks').should.be.true()
    await menu.read('isChecked', 'Pedro Duarte').should.be.true()
    const sub = menu.sub('More Tools')
    await sub.open()
    await the(sub.items).should.eql(['Save Page...'])
    await the(sub.side).should.equal('right')
    await a11yAudit()
    await menu.select('Show Bookmarks')
    await the(state.checked).should.be.false()
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

module('Integration | primitives | context-menu, Floating UI', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)

  placementTests(hooks)
})
