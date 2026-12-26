import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { MenuHarness, menuOf } from 'test-app/tests/helpers/harnesses/primitives/dropdown-menu'
import { render, settled } from '@ember/test-helpers'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { DropdownMenu, Menu } from '@ember-joinery/primitives/dropdown-menu'
import { isScrollLocked } from '@ember-joinery/primitives/scroll-lock'
import {
  hover,
  pressKey,
  pressOutside,
  setupAnchorFallback,
  the,
  typeKeys,
  unhover,
  type TestHooks,
} from '@ember-joinery/test-support'

/** Fixed sizes and none of the browser's popover styles, so edges line up. */
const Styles = <template>
  <style>
    .dm-stage {
      position: fixed;
      top: 100px;
      left: 200px;
    }
    .dm-trigger {
      width: 80px;
      height: 24px;
      padding: 0;
      border: 0;
    }
    .dm-content {
      width: 160px;
      margin: 0;
      padding: 0;
      border: 0;
      overflow: visible;
    }
    .dm-content [role^="menuitem"] {
      height: 24px;
    }
  </style>
</template>

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

const rect = (element: Element) => element.getBoundingClientRect()

/** How far apart two lengths are, to check that they are within 1px. */
const gap = (actual: number, expected: number) => the(Math.abs(actual - expected))

class State {
  @tracked open = false
  @tracked checked: boolean | 'indeterminate' = false
  @tracked value = 'bottom'
  changes: unknown[] = []
  selected: string[] = []
  setOpen = (open: boolean) => {
    this.changes.push(open)
    this.open = open
  }
  setChecked = (checked: boolean) => {
    this.changes.push(checked)
    this.checked = checked
  }
  setValue = (value: string) => {
    this.changes.push(value)
    this.value = value
  }
  select = (name: string) => this.selected.push(name)
  keepOpen = (event: Event) => event.preventDefault()
}

/** Placement, in both ways of anchoring: each module runs these. */
function placementTests(hooks: TestHooks) {
  void hooks

  test('its content goes below the trigger, centred and touching it, as Radix’s', async function () {
    await render(
      <template>
        <Styles />
        <div class="dm-stage">
          <DropdownMenu @defaultOpen={{true}} as |m|>
            <m.Trigger class="dm-trigger">Open</m.Trigger>
            <m.Content class="dm-content"><m.Item>Profile</m.Item></m.Content>
          </DropdownMenu>
        </div>
      </template>,
    )
    const menu = new MenuHarness()
    const t = rect(menu.trigger)
    const c = rect(menu.content!)
    // touching the trigger
    await gap(c.top, t.bottom).should.not.be.above(1)
    // centred
    await gap(c.left + c.width / 2, t.left + t.width / 2).should.not.be.above(1)
    await menu.read('side').should.equal('bottom')
    await menu.read('align').should.equal('center')
    await a11yAudit()
  })

  test('a submenu goes beside its trigger, aligned with its top; on the left, right to left', async function () {
    await render(
      <template>
        <Styles />
        <div class="dm-stage">
          <DropdownMenu @defaultOpen={{true}} as |m|>
            <m.Trigger class="dm-trigger">Open</m.Trigger>
            <m.Content class="dm-content" @align="start">
              <m.Sub as |s|>
                <s.Trigger>Invite users</s.Trigger>
                <s.Content class="dm-content"><m.Item>Email</m.Item></s.Content>
              </m.Sub>
            </m.Content>
          </DropdownMenu>
        </div>
        <div class="dm-stage" style="left: 600px" dir="rtl">
          <DropdownMenu @name="rtl" @defaultOpen={{true}} as |m|>
            <m.Trigger class="dm-trigger">فتح</m.Trigger>
            <m.Content class="dm-content" @align="start">
              <m.Sub as |s|>
                <s.Trigger>دعوة</s.Trigger>
                <s.Content class="dm-content"><m.Item>بريد</m.Item></s.Content>
              </m.Sub>
            </m.Content>
          </DropdownMenu>
        </div>
      </template>,
    )
    const ltr = new MenuHarness().sub('Invite users')
    await ltr.open()
    const trigger = rect(ltr.trigger)
    const content = rect(ltr.content!)
    // on the right
    await gap(content.left, rect(menuOf(ltr.trigger)).right).should.not.be.above(1)
    // level with the trigger
    await gap(content.top, trigger.top).should.not.be.above(1)
    await the(ltr.side).should.equal('right')

    const rtl = new MenuHarness('rtl').sub('دعوة')
    await rtl.open()
    const rtlContent = rect(rtl.content!)
    // on the left
    await gap(rtlContent.right, rect(menuOf(rtl.trigger)).left).should.not.be.above(1)
    await the(rtl.side).should.equal('left')
    await a11yAudit()
  })
}

module('Integration | primitives | dropdown-menu', function (hooks) {
  setupRenderingTest(hooks)

  placementTests(hooks)

  test('closed, it renders a menu button and no content', async function () {
    await render(
      <template>
        <DropdownMenu @name="account" as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content><m.Item>Profile</m.Item></m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness('account')
    await menu.tagNameOf('trigger').should.equal('button')
    await menu.attributeOf('trigger', 'type').should.equal('button')
    await menu.attributeOf('trigger', 'aria-haspopup').should.equal('menu')
    await menu.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await menu.attributeOf('trigger', 'data-state').should.equal('closed')
    await menu.attributeOf('trigger', 'aria-controls').should.be.null()
    await menu.attributeOf('trigger', 'id').should.not.be.null()
    await menu.read('isOpen').should.be.false()
    // no content while closed
    await menu.read('content').should.be.null()
    await menu.styleOf('element', 'display').should.equal('contents')
    await a11yAudit()
  })

  test('a press opens it: a menu named by its trigger, in the top layer, with focus on the menu', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Group>
              <m.Label>My Account</m.Label>
              <m.Item>Profile</m.Item>
              <m.Item>Billing</m.Item>
            </m.Group>
            <m.Separator />
            <m.Item>Log out</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.read('isOpen').should.be.true()
    // in the top layer
    await menu.read('isShown').should.be.true()
    const content = menu.content!
    await menu.attributeOf('content', 'role').should.equal('menu')
    await menu.attributeOf('content', 'aria-orientation').should.equal('vertical')
    await menu.attributeOf('content', 'data-state').should.equal('open')
    await menu.attributeOf('content', 'aria-labelledby').should.equal(menu.trigger.id)
    await menu.attributeOf('content', 'data-test-jn-owner').should.equal(menu.element.id)
    await menu.attributeOf('trigger', 'aria-controls').should.equal(content.id)
    await menu.attributeOf('trigger', 'data-state').should.equal('open')
    // its trigger names it
    await menu.read('label').should.equal('Account')
    await menu.read('items').should.eql(['Profile', 'Billing', 'Log out'])
    await menu.read('labels').should.eql(['My Account'])
    await menu.read('separators').should.equal(1)
    await the(menu.groups).should.not.have.length(0)
    await menu.attributeOf(menu.firstSeparator, 'aria-orientation').should.equal('horizontal')
    for (const item of menu.itemElements) {
      await menu.attributeOf(item, 'role').should.equal('menuitem')
      await menu.attributeOf(item, 'tabindex').should.equal('-1')
    }
    // a press leaves focus on the menu, not an item
    await menu.isFocusedAt('content').should.be.true()
    await menu.read('highlighted').should.be.null()
    // the press kept focus off the trigger
    await menu.isFocusedAt('trigger').should.be.false()
    await a11yAudit()
  })

  test('the keyboard opens it on the first item: Enter, Space and ArrowDown', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Item @disabled={{true}}>Profile</m.Item>
            <m.Item>Billing</m.Item>
            <m.Item>Log out</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    for (const key of ['Enter', ' ', 'ArrowDown'] as const) {
      await menu.openWithKeyboard(key)
      // the key opens it
      await menu.read('isOpen').should.be.true()
      // on the first item it can focus
      await menu.read('highlighted').should.equal('Billing')
      await menu.attributeOf(menu.item('Billing'), 'data-highlighted').should.not.be.null()
      await menu.pressEscape()
      await menu.read('isOpen').should.be.false()
      // Escape puts focus back on the trigger
      await menu.isFocusedAt('trigger').should.be.true()
    }
    await menu.locate('trigger').focus()
    // the trigger takes the key
    await the(await pressKey('Enter')).should.be.true()
    // Enter on the first item selects it
    await the(await pressKey('Enter')).should.be.true()
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the arrow keys, Home and End move between the items, skipping disabled ones', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Item>Profile</m.Item>
            <m.Item @disabled={{true}}>Billing</m.Item>
            <m.Separator />
            <m.Item>Settings</m.Item>
            <m.Item>Log out</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.openWithKeyboard()
    await menu.read('highlighted').should.equal('Profile')
    await pressKey('ArrowDown')
    // past the disabled item
    await menu.read('highlighted').should.equal('Settings')
    await pressKey('ArrowDown')
    await menu.read('highlighted').should.equal('Log out')
    await pressKey('ArrowDown')
    // no further without @loop
    await menu.read('highlighted').should.equal('Log out')
    await pressKey('Home')
    await menu.read('highlighted').should.equal('Profile')
    await pressKey('ArrowUp')
    // no further without @loop
    await menu.read('highlighted').should.equal('Profile')
    await pressKey('End')
    await menu.read('highlighted').should.equal('Log out')
    await pressKey('PageUp')
    await menu.read('highlighted').should.equal('Profile')
    await pressKey('PageDown')
    await menu.read('highlighted').should.equal('Log out')
    // Tab stays in the menu
    await the(await pressKey('Tab')).should.be.true()
    await menu.read('highlighted').should.equal('Log out')
    await menu.read('isDisabled', 'Billing').should.be.true()
    await menu.attributeOf(menu.item('Billing'), 'data-disabled').should.not.be.null()
    await menu.attributeOf(menu.item('Billing'), 'aria-disabled').should.equal('true')
    await a11yAudit()
  })

  test('@loop goes round; opened by a press, the arrows start from the ends', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content @loop={{true}}>
            <m.Item>Profile</m.Item>
            <m.Item>Billing</m.Item>
            <m.Item>Log out</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.read('highlighted').should.be.null()
    await pressKey('ArrowUp')
    // ArrowUp from the menu goes to the last
    await menu.read('highlighted').should.equal('Log out')
    await pressKey('ArrowDown')
    // round to the first
    await menu.read('highlighted').should.equal('Profile')
    await pressKey('ArrowUp')
    // and back round
    await menu.read('highlighted').should.equal('Log out')
    await menu.close()
    await menu.open()
    await pressKey('ArrowDown')
    // ArrowDown from the menu goes to the first
    await menu.read('highlighted').should.equal('Profile')
    await a11yAudit()
  })

  test('typing moves to the item whose text starts with what is typed', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Item>Profile</m.Item>
            <m.Item @onSelect={{fn state.select "billing"}}>Billing</m.Item>
            <m.Item @disabled={{true}}>Blocked</m.Item>
            <m.Item>Bookmarks</m.Item>
            <m.Item @textValue="settings">⚙ Settings</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.openWithKeyboard()
    await typeKeys('b')
    await menu.read('highlighted').should.equal('Billing')
    await typeKeys('b')
    // the same letter again moves on, past a disabled item
    await menu.read('highlighted').should.equal('Bookmarks')
    await typeKeys('b')
    // and round
    await menu.read('highlighted').should.equal('Billing')
    await new Promise(resolve => setTimeout(resolve, 1100))
    await typeKeys('se')
    // @textValue is what it matches
    await menu.read('highlighted').should.equal('⚙ Settings')
    await new Promise(resolve => setTimeout(resolve, 1100))
    await typeKeys('bi')
    await menu.read('highlighted').should.equal('Billing')
    await pressKey(' ')
    // Space while typing is part of the search, not a press
    await menu.read('isOpen').should.be.true()
    await the(state.selected).should.eql([])
    await new Promise(resolve => setTimeout(resolve, 1100))
    await pressKey(' ')
    // Space selects once the search is over
    await the(state.selected).should.eql(['billing'])
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('selecting an item calls @onSelect, closes the menu and puts focus back on the trigger', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Item @onSelect={{fn state.select "profile"}}>Profile</m.Item>
            <m.Item @onSelect={{state.keepOpen}}>Stay</m.Item>
            <m.Item @disabled={{true}} @onSelect={{fn state.select "billing"}}>Billing</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.select('Stay')
    // @onSelect’s preventDefault() keeps it open
    await menu.read('isOpen').should.be.true()
    await menu.clickItem('Billing')
    // a disabled item selects nothing
    await menu.read('isOpen').should.be.true()
    await menu.select('Profile')
    await the(state.selected).should.eql(['profile'])
    await menu.read('isOpen').should.be.false()
    await menu.isFocusedAt('trigger').should.be.true()

    await menu.openWithKeyboard()
    await pressKey(' ')
    // Space selects the focused item
    await the(state.selected).should.eql(['profile', 'profile'])
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a press on the trigger, dragged to an item and let go there, selects it', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Item @onSelect={{fn state.select "profile"}}>Profile</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.pointer('pointerdown')
    await menu.read('isOpen').should.be.true()
    await menu.pointer('pointerup', menu.item('Profile'))
    await the(state.selected).should.eql(['profile'])
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the pointer focuses the items it rests on, and leaving one gives focus back to the menu', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content>
            <m.Item>Profile</m.Item>
            <m.Item @disabled={{true}}>Billing</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.hover('Profile')
    await menu.read('highlighted').should.equal('Profile')
    await menu.attributeOf(menu.item('Profile'), 'data-highlighted').should.not.be.null()
    await unhover(menu.item('Profile'), { side: 'top' })
    // back on the menu
    await menu.isFocusedAt('content').should.be.true()
    await menu.attributeOf(menu.item('Profile'), 'data-highlighted').should.be.null()
    await menu.hover('Billing')
    // a disabled item takes no focus
    await menu.read('highlighted').should.be.null()
    await hover(menu.item('Profile'), { pointerType: 'touch' })
    // a touch doesn’t hover
    await menu.read('highlighted').should.be.null()
    await a11yAudit()
  })

  test('Escape and a press outside close it; @open and @onOpenChange control it', async function () {
    const state = new State()
    await render(
      <template>
        <button type="button" class="outside">Outside</button>
        <DropdownMenu @open={{state.open}} @onOpenChange={{state.setOpen}} as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content><m.Item>Profile</m.Item></m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.read('isOpen').should.be.true()
    await the(state.changes).should.eql([true])
    await menu.pressEscape()
    await menu.read('isOpen').should.be.false()
    await the(state.changes).should.eql([true, false])
    await menu.open()
    await pressOutside()
    // a press outside closes it
    await menu.read('isOpen').should.be.false()
    await menu.open()
    // The pointer going down on the page, which a modal menu keeps from reaching anything there.
    await menu.pointer('pointerdown', document.documentElement)
    await menu.read('isOpen').should.be.false()
    // a modal menu still gives focus back to the trigger
    await menu.isFocusedAt('trigger').should.be.true()
    state.open = true
    await settled()
    // opened by @open
    await menu.read('isShown').should.be.true()
    await a11yAudit()
  })

  test('modal (the default), it keeps the pointer, focus and scrolling off the page, which is inert', async function () {
    await render(
      <template>
        <p class="page" data-test-page>The page</p>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <m.Content><m.Item>Profile</m.Item></m.Content>
        </DropdownMenu>
        <DropdownMenu @name="plain" @modal={{false}} as |m|>
          <m.Trigger>Plain</m.Trigger>
          <m.Content><m.Item>Profile</m.Item></m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    // the page ignores the pointer
    await the(document.body.style.pointerEvents).should.equal('none')
    // and doesn’t scroll
    await the(isScrollLocked()).should.be.true()
    // and is inert
    await fixture('page').attributeOf('element', 'inert').should.equal('')
    await menu.pressEscape()
    await the(document.body.style.pointerEvents).should.equal('')
    await the(isScrollLocked()).should.be.false()
    await fixture('page').attributeOf('element', 'inert').should.be.null()

    const plain = new MenuHarness('plain')
    await plain.open()
    // a non-modal one leaves the page be
    await the(document.body.style.pointerEvents).should.equal('')
    await the(isScrollLocked()).should.be.false()
    await fixture('page').attributeOf('element', 'inert').should.be.null()
    await menu.locate('trigger').focus()
    // focus going outside a non-modal menu closes it
    await plain.read('isOpen').should.be.false()
    // and leaves focus where it went
    await menu.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('checkbox items: their state, which is yours, and the indicator', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>View</m.Trigger>
          <m.Content>
            <m.CheckboxItem
              @checked={{state.checked}}
              @onCheckedChange={{state.setChecked}}
              as |item|
            >
              <item.Indicator class="check">✓</item.Indicator>
              Panel
            </m.CheckboxItem>
            <m.CheckboxItem @checked={{true}} as |item|>
              <item.Indicator class="check">✓</item.Indicator>
              Fixed
            </m.CheckboxItem>
            <m.CheckboxItem>Off</m.CheckboxItem>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.read('role', 'Panel').should.equal('menuitemcheckbox')
    await menu.read('isChecked', 'Panel').should.be.false()
    await menu.attributeOf(menu.item('Panel'), 'data-state').should.equal('unchecked')
    // no indicator while unchecked
    await menu.locate(menu.checkOf('Panel')).should.be.absent()
    await menu.read('isChecked', 'Fixed').should.be.true()
    await menu.attributeOf(menu.item('Fixed'), 'data-state').should.equal('checked')
    await menu.locate(menu.checkOf('Fixed')).should.not.be.absent()
    await menu.attributeOf(menu.checkOf('Fixed'), 'data-state').should.equal('checked')
    // unchecked without @checked
    await menu.read('checked', 'Off').should.equal('false')
    await a11yAudit()

    await menu.select('Panel')
    // selecting closes the menu
    await menu.read('isOpen').should.be.false()
    await the(state.changes).should.eql([true])
    await menu.open()
    await menu.read('isChecked', 'Panel').should.be.true()
    await menu.select('Fixed')
    await menu.open()
    // @checked without a handler stays
    await menu.read('isChecked', 'Fixed').should.be.true()

    state.checked = 'indeterminate'
    await settled()
    await menu.read('checked', 'Panel').should.equal('mixed')
    await menu.attributeOf(menu.item('Panel'), 'data-state').should.equal('indeterminate')
    // shown while indeterminate
    await menu.locate(menu.checkOf('Panel')).should.not.be.absent()
    await menu.select('Panel')
    // indeterminate asks for checked
    await the(state.changes).should.eql([true, true])
    await a11yAudit()
  })

  test('radio items: the one whose value is the group’s is checked', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Position</m.Trigger>
          <m.Content>
            <m.RadioGroup @value={{state.value}} @onValueChange={{state.setValue}} as |g|>
              <g.Item @value="top" as |item|><item.Indicator>●</item.Indicator>Top</g.Item>
              <g.Item @value="bottom" as |item|><item.Indicator>●</item.Indicator>Bottom</g.Item>
            </m.RadioGroup>
            <m.Separator />
            <m.RadioGroup @value="light" as |g|>
              <g.Item @value="light">Light</g.Item>
              <g.Item @value="dark">Dark</g.Item>
            </m.RadioGroup>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    await menu.read('role', 'Top').should.equal('menuitemradio')
    await menu.read('isChecked', 'Top').should.be.false()
    await menu.read('isChecked', 'Bottom').should.be.true()
    await menu.attributeOf(menu.item('Bottom'), 'data-state').should.equal('checked')
    await menu.attributeOf(menu.item('Bottom'), 'data-test-jn-value').should.equal('bottom')
    await menu.textOf(menu.indicatorOf('Bottom')).should.equal('●')
    await menu.locate(menu.indicatorOf('Top')).should.be.absent()
    const groups = menu.radioGroups
    await the(groups).should.have.length(2)
    await menu.attributeOf(groups[0] ?? null, 'role').should.equal('group')
    await menu.read('isChecked', 'Light').should.be.true()
    await a11yAudit()

    await menu.select('Top')
    await the(state.changes).should.eql(['top'])
    await menu.open()
    await menu.read('isChecked', 'Top').should.be.true()
    await menu.read('isChecked', 'Bottom').should.be.false()
    await menu.select('Dark')
    await menu.open()
    // @value without a handler stays
    await menu.read('isChecked', 'Light').should.be.true()
    await a11yAudit()
  })

  test('a submenu opens on hover, keeping focus on its trigger', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Team</m.Trigger>
          <m.Content>
            <m.Item>Team</m.Item>
            <m.Sub as |s|>
              <s.Trigger>Invite users</s.Trigger>
              <s.Content>
                <m.Item>Email</m.Item>
                <m.Item>Message</m.Item>
              </s.Content>
            </m.Sub>
            <m.Item>New Team</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    const sub = menu.sub('Invite users')
    await menu.attributeOf(sub.trigger, 'role').should.equal('menuitem')
    await menu.attributeOf(sub.trigger, 'aria-haspopup').should.equal('menu')
    await menu.attributeOf(sub.trigger, 'aria-expanded').should.equal('false')
    await menu.attributeOf(sub.trigger, 'data-state').should.equal('closed')
    // its items are its own
    await menu.read('items').should.eql(['Team', 'Invite users', 'New Team'])
    await sub.open()
    await the(sub.isOpen).should.be.true()
    // in the top layer
    await the(sub.isShown).should.be.true()
    await menu.attributeOf(sub.trigger, 'aria-expanded').should.equal('true')
    await menu.attributeOf(sub.trigger, 'data-state').should.equal('open')
    // focus stays on the trigger
    await menu.isFocusedAt(sub.trigger).should.be.true()
    await menu.attributeOf(sub.content, 'role').should.equal('menu')
    await menu.attributeOf(sub.content, 'aria-labelledby').should.equal(sub.trigger.id)
    await menu
      .attributeOf(sub.content, 'id')
      .should.equal(sub.trigger.getAttribute('aria-controls'))
    await the(sub.label).should.equal('Invite users')
    await the(sub.items).should.eql(['Email', 'Message'])
    await a11yAudit()

    await menu.hover('New Team')
    // another item closes it
    await the(sub.isOpen).should.be.false()
    await sub.open()
    await sub.select('Email')
    // selecting in a submenu closes the whole menu
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a submenu’s state is its own: @defaultOpen, and @onOpenChange hears it close with the menu it is in', async function () {
    const changes: Record<string, boolean[]> = { invite: [], more: [] }
    const heard = (name: string) => (open: boolean) => changes[name]!.push(open)
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Team</m.Trigger>
          <m.Content>
            <m.Item>Team</m.Item>
            <m.Sub @onOpenChange={{heard "invite"}} as |s|>
              <s.Trigger>Invite users</s.Trigger>
              <s.Content>
                <m.Item>Email</m.Item>
                <m.Sub @defaultOpen={{true}} @onOpenChange={{heard "more"}} as |more|>
                  <more.Trigger>More</more.Trigger>
                  <more.Content><m.Item>Slack</m.Item></more.Content>
                </m.Sub>
              </s.Content>
            </m.Sub>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    const sub = menu.sub('Invite users')
    await the(sub.isOpen).should.be.false()
    await sub.open()
    const more = sub.sub('More')
    await the(sub.isOpen).should.be.true()
    // @defaultOpen: it opens with the submenu it is in
    await the(more.isOpen).should.be.true()
    await the(more.isShown).should.be.true()
    await the(changes).should.eql({ invite: [true], more: [] })
    await a11yAudit()

    await menu.hover('Team')
    // another item closes it
    await the(sub.isOpen).should.be.false()
    // a submenu closes with the submenu it is in
    await the(changes).should.eql({ invite: [true, false], more: [false] })

    await sub.open()
    // rendered anew, it starts from @defaultOpen again
    await the(more.isOpen).should.be.true()
    await menu.pressEscape()
    await menu.read('isOpen').should.be.false()
    await the(changes).should.eql({ invite: [true, false, true, false], more: [false, false] })
    await a11yAudit()
  })

  test('a submenu’s state is yours with @open and @onOpenChange, which hears it close with its menu and as it goes', async function () {
    class SubState {
      @tracked open = false
      @tracked shown = true
      changes: boolean[] = []
      setOpen = (open: boolean) => {
        this.changes.push(open)
        this.open = open
      }
    }
    const state = new SubState()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Team</m.Trigger>
          <m.Content>
            <m.Item>Team</m.Item>
            {{#if state.shown}}
              <m.Sub @open={{state.open}} @onOpenChange={{state.setOpen}} as |s|>
                <s.Trigger>Invite users</s.Trigger>
                <s.Content><m.Item>Email</m.Item></s.Content>
              </m.Sub>
            {{/if}}
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.open()
    const sub = menu.sub('Invite users')
    await sub.open()
    await the(sub.isOpen).should.be.true()
    await the(state.changes).should.eql([true])
    state.open = false
    await settled()
    // closed by @open
    await the(sub.isOpen).should.be.false()
    state.open = true
    await settled()
    // opened by @open
    await the(sub.isOpen).should.be.true()
    await the(sub.isShown).should.be.true()
    await a11yAudit()

    await menu.pressEscape()
    await menu.read('isOpen').should.be.false()
    // its menu closing closes it, through @onOpenChange
    await the(state.changes).should.eql([true, false])
    await the(state.open).should.be.false()
    await menu.open()
    // so its menu opens with it closed
    await the(sub.isOpen).should.be.false()

    state.open = true
    await settled()
    await the(sub.isOpen).should.be.true()
    state.shown = false
    await settled()
    // it closes as it goes, as Radix’s does
    await the(state.changes).should.eql([true, false, false])
    await the(state.open).should.be.false()
    await a11yAudit()
  })

  test('the keyboard opens a submenu on its first item, and the arrow back closes it', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Team</m.Trigger>
          <m.Content>
            <m.Sub as |s|>
              <s.Trigger>Invite users</s.Trigger>
              <s.Content>
                <m.Item>Email</m.Item>
                <m.Sub as |more|>
                  <more.Trigger>More</more.Trigger>
                  <more.Content><m.Item>Slack</m.Item></more.Content>
                </m.Sub>
              </s.Content>
            </m.Sub>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.openWithKeyboard()
    await menu.read('highlighted').should.equal('Invite users')
    const sub = menu.sub('Invite users')
    for (const key of ['ArrowRight', 'Enter', ' ']) {
      await pressKey(key)
      // the key opens it
      await the(sub.isOpen).should.be.true()
      // on its first item
      await the(sub.highlighted).should.equal('Email')
      await pressKey('ArrowLeft')
      // ArrowLeft closes it
      await the(sub.isOpen).should.be.false()
      // and goes back to its trigger
      await menu.isFocusedAt(sub.trigger).should.be.true()
      await menu.read('isOpen').should.be.true()
    }
    await pressKey('ArrowRight')
    await pressKey('ArrowDown')
    const more = sub.sub('More')
    await pressKey('ArrowRight')
    // a submenu of a submenu
    await the(more.isOpen).should.be.true()
    await the(more.highlighted).should.equal('Slack')
    await pressKey('ArrowLeft')
    await the(more.isOpen).should.be.false()
    // only the innermost closes
    await the(sub.isOpen).should.be.true()
    await menu.isFocusedAt(more.trigger).should.be.true()
    await pressKey('ArrowRight')
    await pressKey('Escape')
    // Escape in a submenu closes the whole menu
    await menu.read('isOpen').should.be.false()
    await menu.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('right to left, ArrowLeft opens a submenu and ArrowRight closes it', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <DropdownMenu as |m|>
            <m.Trigger>الفريق</m.Trigger>
            <m.Content>
              <m.Sub as |s|>
                <s.Trigger>دعوة المستخدمين</s.Trigger>
                <s.Content><m.Item>البريد</m.Item></s.Content>
              </m.Sub>
            </m.Content>
          </DropdownMenu>
        </DirectionProvider>
        <DropdownMenu @name="explicit" @dir="rtl" as |m|>
          <m.Trigger>Explicit</m.Trigger>
          <m.Content>
            <m.Sub as |s|>
              <s.Trigger>More</s.Trigger>
              <s.Content><m.Item>Email</m.Item></s.Content>
            </m.Sub>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.openWithKeyboard()
    const sub = menu.sub('دعوة المستخدمين')
    await pressKey('ArrowRight')
    // ArrowRight points away from it
    await the(sub.isOpen).should.be.false()
    await pressKey('ArrowLeft')
    await the(sub.isOpen).should.be.true()
    await the(sub.side).should.equal('left')
    await pressKey('ArrowRight')
    await the(sub.isOpen).should.be.false()
    await menu.pressEscape()

    const explicit = new MenuHarness('explicit')
    await explicit.openWithKeyboard()
    // @dir goes on the content
    await explicit.attributeOf('content', 'dir').should.equal('rtl')
    await pressKey('ArrowLeft')
    // @dir decides the keys
    await the(explicit.sub('More').isOpen).should.be.true()
    await a11yAudit()
  })

  test('the pointer crossing another item on its way to the open submenu leaves it open', async function () {
    await render(
      <template>
        <Styles />
        <div class="dm-stage">
          <DropdownMenu @defaultOpen={{true}} as |m|>
            <m.Trigger class="dm-trigger">Open</m.Trigger>
            <m.Content class="dm-content" @align="start">
              <m.Sub as |s|>
                <s.Trigger>Invite users</s.Trigger>
                <s.Content class="dm-content">
                  <m.Item>Email</m.Item>
                  <m.Item>Message</m.Item>
                  <m.Item>Slack</m.Item>
                </s.Content>
              </m.Sub>
              <m.Item>New Team</m.Item>
            </m.Content>
          </DropdownMenu>
        </div>
      </template>,
    )
    const menu = new MenuHarness()
    const sub = menu.sub('Invite users')
    await sub.open()
    const trigger = rect(sub.trigger)
    const next = menu.item('New Team')
    // The pointer leaves the trigger through its bottom edge, near its right end, heading down
    // and right towards the submenu, and crosses "New Team" on the way.
    const exit = { x: trigger.right - 10, y: trigger.bottom }
    const move = (type: string, target: Element, point: { x: number; y: number }) =>
      target.dispatchEvent(
        new PointerEvent(type, {
          bubbles: type !== 'pointerleave',
          cancelable: type !== 'pointerleave',
          clientX: point.x,
          clientY: point.y,
          pointerType: 'mouse',
        }),
      )
    move('pointermove', sub.trigger, { x: exit.x - 4, y: exit.y - 4 })
    move('pointerleave', sub.trigger, exit)
    move('pointermove', next, { x: exit.x + 6, y: exit.y + 4 })
    await settled()
    // still open
    await the(sub.isOpen).should.be.true()
    // the item crossed doesn’t take focus
    await menu.isFocusedAt(next).should.be.false()

    // Heading the other way, the pointer is off the grace area: the item takes focus, and the
    // submenu closes.
    move('pointermove', next, { x: rect(next).left + 10, y: rect(next).top + 12 })
    await settled()
    await menu.isFocusedAt(next).should.be.true()
    await the(sub.isOpen).should.be.false()
    await a11yAudit()
  })

  test('a disabled link item does not follow its link, and the menu stays open', async function () {
    const followed: boolean[] = []
    const record = (event: Event) => {
      if (!(event.target as Element).closest('a')) return
      followed.push(!event.defaultPrevented)
      // so the test page never follows a link
      event.preventDefault()
    }
    document.addEventListener('click', record)
    try {
      await render(
        <template>
          <DropdownMenu as |m|>
            <m.Trigger>Open</m.Trigger>
            <m.Content>
              <m.LinkItem @href="#billing" @disabled={{true}}>Billing</m.LinkItem>
              <m.LinkItem @href="https://example.com/" @disabled={{true}}>Docs</m.LinkItem>
              <m.Item>Settings</m.Item>
            </m.Content>
          </DropdownMenu>
        </template>,
      )
      const menu = new MenuHarness()
      await menu.open()
      await menu.attributeOf(menu.item('Billing'), 'aria-disabled').should.equal('true')
      await menu.clickItem('Billing')
      await menu.clickItem('Docs')
      // the browser follows neither link
      await the(followed).should.eql([false, false])
      await menu.read('isOpen').should.be.true()
      await a11yAudit()
    } finally {
      document.removeEventListener('click', record)
    }
  })

  test('your own elements, with the modifiers: a trigger, an item, a link item', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <span role="button" tabindex="0" class="mine" {{m.trigger}}>Mine</span>
          <m.Content>
            <a href="#profile" {{m.item onSelect=(fn state.select "profile")}}>Profile</a>
            <m.LinkItem @href="#billing">Billing</m.LinkItem>
            <m.Item @as="button">Settings</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.classesOf('trigger').should.include('mine')
    await menu.attributeOf('trigger', 'aria-haspopup').should.equal('menu')
    await menu.open()
    await menu.tagNameOf(menu.item('Profile')).should.equal('a')
    await menu.attributeOf(menu.item('Profile'), 'role').should.equal('menuitem')
    await menu.tagNameOf(menu.item('Billing')).should.equal('a')
    await menu.attributeOf(menu.item('Billing'), 'href').should.equal('#billing')
    await menu.tagNameOf(menu.item('Settings')).should.equal('button')
    await a11yAudit()
    await menu.select('Profile')
    await the(state.selected).should.eql(['profile'])
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('ember-primitives’ Menu: Trigger, Content’s Item, LinkItem and Separator, and its positioning', async function () {
    const state = new State()
    await render(
      <template>
        <Styles />
        <div class="dm-stage">
          <Menu @placement="top" @offsetOptions={{8}} as |m|>
            <m.Trigger class="dm-trigger" @stopPropagation={{true}}>Options</m.Trigger>
            <m.Content class="dm-content" as |c|>
              <c.Item @onSelect={{fn state.select "one"}}>Item 1</c.Item>
              <c.Separator />
              <c.LinkItem @href="https://example.com/">Item 3</c.LinkItem>
            </m.Content>
          </Menu>
        </div>
      </template>,
    )
    const menu = new MenuHarness()
    let clicks = 0
    const count = () => clicks++
    document.addEventListener('click', count)
    await menu.open()
    document.removeEventListener('click', count)
    // @stopPropagation keeps the click on the trigger
    await the(clicks).should.equal(0)
    await menu.read('items').should.eql(['Item 1', 'Item 3'])
    // @placement
    await menu.read('side').should.equal('top')
    // @offsetOptions
    await gap(rect(menu.trigger).top - rect(menu.content!).bottom, 8).should.not.be.above(1)
    await menu.attributeOf(menu.item('Item 3'), 'target').should.equal('_blank')
    await menu.attributeOf(menu.item('Item 3'), 'rel').should.equal('noreferrer noopener')
    await menu.select('Item 1')
    await the(state.selected).should.eql(['one'])
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a disabled trigger opens nothing', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger @disabled={{true}}>Account</m.Trigger>
          <m.Content><m.Item>Profile</m.Item></m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await menu.read('isTriggerDisabled').should.be.true()
    await menu.attributeOf('trigger', 'data-disabled').should.not.be.null()
    // A disabled button hears nothing from a user; sent anyway, the events open nothing.
    const init = { bubbles: true, cancelable: true, button: 0, pointerType: 'mouse' }
    menu.trigger.dispatchEvent(new PointerEvent('pointerdown', init))
    menu.trigger.dispatchEvent(new KeyboardEvent('keydown', { ...init, key: 'Enter' }))
    await settled()
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('its yields: isOpen, open, close, toggle and setOpen, and an Arrow', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Account</m.Trigger>
          <button type="button" class="open" data-test-open {{on "click" m.open}}>open</button>
          <span class="state" data-test-state>{{if m.isOpen "open" "closed"}}</span>
          <m.Content class="dm-content">
            <m.Item>Profile</m.Item>
            <button
              type="button"
              class="close"
              data-test-close
              {{on "click" (fn m.setOpen false)}}
            >close</button>
            <m.Arrow class="arrow" />
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new MenuHarness()
    await fixture('open').locate().click()
    await fixture('state').textOf().should.equal('open')
    await the(menu.arrows).should.not.have.length(0)
    await fixture('close').locate().click()
    await fixture('state').textOf().should.equal('closed')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})

module('Integration | primitives | dropdown-menu, Floating UI', function (hooks) {
  setupRenderingTest(hooks)
  setupAnchorFallback(hooks)

  placementTests(hooks)
})
