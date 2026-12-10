import { module, test } from 'qunit'
import type { TOC } from '@ember/component/template-only'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { focus, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Menubar } from '@ember-joinery/primitives/menubar'
import { MenubarHarness, pressKey, tab, the } from '@ember-joinery/test-support'

/** Fixed sizes and none of the browser's popover styles, so edges line up. */
const Styles = <template>
  <style>
    .mb-stage {
      position: fixed;
      top: 100px;
      left: 200px;
    }
    .mb-bar {
      display: flex;
    }
    .mb-trigger {
      width: 60px;
      height: 24px;
      padding: 0;
      border: 0;
    }
    .mb-content {
      width: 160px;
      margin: 0;
      padding: 0;
      border: 0;
      overflow: visible;
    }
    .mb-content [role^="menuitem"] {
      height: 24px;
    }
  </style>
</template>

class State {
  @tracked value = ''
  @tracked bookmarks = false
  @tracked person = 'benoit'
  changes: string[] = []
  selected: string[] = []
  setValue = (value: string) => {
    this.changes.push(value)
    this.value = value
  }
  setBookmarks = (checked: boolean) => (this.bookmarks = checked)
  setPerson = (person: string) => (this.person = person)
  select = (name: string) => () => this.selected.push(name)
}

/** A three-menu bar: File (with a Share submenu), Edit (Cut disabled), View, as upstream's demo. */
const Bar: TOC<{ Args: { state: State; loop?: boolean; editDisabled?: boolean } }> = <template>
  <Styles />
  <div class="mb-stage">
    <Menubar
      class="mb-bar"
      @value={{@state.value}}
      @onValueChange={{@state.setValue}}
      @loop={{@loop}}
      @name="app"
      as |bar|
    >
      <bar.Menu @value="file" as |m|>
        <m.Trigger class="mb-trigger">File</m.Trigger>
        <m.Content class="mb-content">
          <m.Item @onSelect={{@state.select "new-tab"}}>New Tab</m.Item>
          <m.Item>New Window</m.Item>
          <m.Separator />
          <m.Sub as |s|>
            <s.Trigger>Share</s.Trigger>
            <s.Content class="mb-content">
              <m.Item>Email link</m.Item>
              <m.Item>Messages</m.Item>
            </s.Content>
          </m.Sub>
          <m.Item>Print...</m.Item>
        </m.Content>
      </bar.Menu>
      <bar.Menu @value="edit" as |m|>
        <m.Trigger class="mb-trigger" @disabled={{@editDisabled}}>Edit</m.Trigger>
        <m.Content class="mb-content">
          <m.Item>Undo</m.Item>
          <m.Item @disabled={{true}}>Cut</m.Item>
          <m.Item>Paste</m.Item>
        </m.Content>
      </bar.Menu>
      <bar.Menu @value="view" as |m|>
        <m.Trigger class="mb-trigger">View</m.Trigger>
        <m.Content class="mb-content">
          <m.CheckboxItem
            @checked={{@state.bookmarks}}
            @onCheckedChange={{@state.setBookmarks}}
          >Bookmarks Bar</m.CheckboxItem>
          <m.RadioGroup @value={{@state.person}} @onValueChange={{@state.setPerson}} as |g|>
            <g.Item @value="andy">Andy</g.Item>
            <g.Item @value="benoit">Benoit</g.Item>
          </m.RadioGroup>
        </m.Content>
      </bar.Menu>
    </Menubar>
  </div>
</template>

module('Integration | primitives | menubar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a menubar of menuitem triggers, one tab stop between them', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness('app')
    await menubar.attributeOf('element', 'role').should.equal('menubar')
    await menubar.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await menubar.read('menus').should.eql(['File', 'Edit', 'View'])
    for (const trigger of menubar.triggers) {
      await menubar.tagNameOf(trigger).should.equal('button')
      await menubar.attributeOf(trigger, 'type').should.equal('button')
      await menubar.attributeOf(trigger, 'role').should.equal('menuitem')
      await menubar.attributeOf(trigger, 'aria-haspopup').should.equal('menu')
      await menubar.attributeOf(trigger, 'aria-expanded').should.equal('false')
      await menubar.attributeOf(trigger, 'aria-controls').should.be.null()
      await menubar.attributeOf(trigger, 'data-state').should.equal('closed')
      await menubar.attributeOf(trigger, 'tabindex').should.equal('-1')
    }
    // Tab enters on the bar
    await menubar.attributeOf('element', 'tabindex').should.equal('0')
    await a11yAudit()

    await tab()
    // Tab goes on to the first trigger
    await menubar.read('focusedTrigger').should.equal('File')
    await menubar.read('tabStop').should.equal('File')
    await menubar.attributeOf(menubar.trigger('File'), 'data-highlighted').should.equal('')
    await a11yAudit()
  })

  test('a press opens a menu, labelled by its trigger; a press on it again closes it', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness('app')
    const file = menubar.menu('File')
    await file.open()
    await the(file.isOpen).should.be.true()
    // the menubar’s value is the menu’s
    await the(state.value).should.equal('file')
    await menubar.read('openMenu').should.equal('File')
    // in the top layer
    await the(file.isShown).should.be.true()
    await menubar.attributeOf(file.content, 'role').should.equal('menu')
    await menubar.attributeOf(file.content, 'data-state').should.equal('open')
    await menubar.attributeOf(file.content, 'data-test-jn-owner').should.equal(menubar.element.id)
    await menubar.attributeOf(file.trigger, 'aria-controls').should.equal(file.content!.id)
    await menubar.attributeOf(file.trigger, 'data-state').should.equal('open')
    await the(file.label).should.equal('File')
    await the(file.items).should.eql(['New Tab', 'New Window', 'Share', 'Print...'])
    // focus goes to the menu, not an item
    await menubar.isFocusedAt(file.content).should.be.true()
    await menubar.read('tabStop').should.equal('File')
    await a11yAudit()

    await file.toggle()
    await the(file.isOpen).should.be.false()
    await the(state.changes).should.eql(['file', ''])
    // focus goes back to its trigger
    await menubar.isFocusedAt(file.trigger).should.be.true()
    await a11yAudit()
  })

  test('below its trigger, at its start, touching it', async function () {
    const state = new State()
    state.value = 'edit'
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    const edit = menubar.menu('Edit')
    const t = edit.trigger.getBoundingClientRect()
    const c = edit.content!.getBoundingClientRect()
    // touching the trigger
    await the(Math.abs(c.top - t.bottom) <= 1).should.be.true()
    // lined up with its start
    await the(Math.abs(c.left - t.left) <= 1).should.be.true()
    await the(edit.side).should.equal('bottom')
    await the(edit.align).should.equal('start')
    await a11yAudit()
  })

  test('the arrow keys move between the triggers, round from the last to the first', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    await focus(menubar.trigger('File'))
    await pressKey('ArrowRight')
    await menubar.read('focusedTrigger').should.equal('Edit')
    // the tab stop moves along
    await menubar.read('tabStop').should.equal('Edit')
    await pressKey('ArrowRight')
    await pressKey('ArrowRight')
    // round to the first
    await menubar.read('focusedTrigger').should.equal('File')
    await pressKey('ArrowLeft')
    // and back to the last
    await menubar.read('focusedTrigger').should.equal('View')
    await pressKey('Home')
    await menubar.read('focusedTrigger').should.equal('File')
    await pressKey('End')
    await menubar.read('focusedTrigger').should.equal('View')
    // they open nothing
    await menubar.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('Enter, Space and ArrowDown open a menu with its first item focused; Escape closes it', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    const file = menubar.menu('File')
    for (const key of ['Enter', ' ', 'ArrowDown'] as const) {
      await file.openWithKeyboard(key)
      // the key opens it
      await the(file.isOpen).should.be.true()
      // its first item has focus
      await the(file.highlighted).should.equal('New Tab')
      await pressKey('ArrowDown')
      await the(file.highlighted).should.equal('New Window')
      await menubar.pressEscape()
      await the(file.isOpen).should.be.false()
      // Escape puts focus back on the trigger
      await menubar.isFocusedAt(file.trigger).should.be.true()
    }
    await file.openWithKeyboard('Enter')
    await pressKey('Tab')
    // Tab stays in the menu
    await the(file.isOpen).should.be.true()
    await a11yAudit()
  })

  test('in an open menu, ArrowRight and ArrowLeft open the next and previous menus', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    await menubar.menu('File').openWithKeyboard()
    await pressKey('ArrowRight')
    const edit = menubar.menu('Edit')
    await menubar.read('openMenu').should.equal('Edit')
    // focus is on the menu, as Radix’s: no item yet
    await menubar.isFocusedAt(edit.content).should.be.true()
    await menubar.read('tabStop').should.equal('Edit')
    await pressKey('ArrowDown')
    await the(edit.highlighted).should.equal('Undo')
    await pressKey('ArrowDown')
    // past the disabled item
    await the(edit.highlighted).should.equal('Paste')
    await pressKey('ArrowRight')
    await menubar.read('openMenu').should.equal('View')
    await pressKey('ArrowRight')
    // round to the first
    await menubar.read('openMenu').should.equal('File')
    await pressKey('ArrowLeft')
    // and back
    await menubar.read('openMenu').should.equal('View')
    await the(state.changes).should.eql(['file', 'edit', 'view', 'file', 'view'])
    await menubar.pressEscape()
    // Escape closes it, focus on its trigger
    await menubar.isFocusedAt(menubar.trigger('View')).should.be.true()
    await a11yAudit()
  })

  test('with @loop false, the arrows stop at the ends', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} @loop={{false}} /></template>)
    const menubar = new MenubarHarness()
    await menubar.menu('View').openWithKeyboard()
    await pressKey('ArrowRight')
    // no menu after the last
    await menubar.read('openMenu').should.equal('View')
    await menubar.pressEscape()
    await pressKey('ArrowRight')
    // the triggers stop too
    await menubar.read('focusedTrigger').should.equal('View')
    await a11yAudit()
  })

  test('a disabled trigger opens nothing, and the arrows skip it', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} @editDisabled={{true}} /></template>)
    const menubar = new MenubarHarness()
    const edit = menubar.menu('Edit')
    await the((edit.trigger as HTMLButtonElement).disabled).should.be.true()
    await menubar.attributeOf(edit.trigger, 'data-disabled').should.equal('')
    await the(edit.isTriggerDisabled).should.be.true()
    await focus(menubar.trigger('File'))
    await pressKey('ArrowRight')
    // past Edit
    await menubar.read('focusedTrigger').should.equal('View')
    await menubar.menu('File').openWithKeyboard()
    await pressKey('ArrowRight')
    // past Edit
    await menubar.read('openMenu').should.equal('View')
    await a11yAudit()
  })

  test('the arrow into a submenu opens it; the arrow back closes only the submenu', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    const file = menubar.menu('File')
    await file.openWithKeyboard()
    await pressKey('ArrowDown')
    await pressKey('ArrowDown')
    await the(file.highlighted).should.equal('Share')
    await pressKey('ArrowRight')
    const share = file.sub('Share')
    // ArrowRight on its trigger opens the submenu
    await the(share.isOpen).should.be.true()
    // not the next menu
    await menubar.read('openMenu').should.equal('File')
    await the(share.highlighted).should.equal('Email link')
    await a11yAudit()
    await pressKey('ArrowLeft')
    // ArrowLeft closes the submenu
    await the(share.isOpen).should.be.false()
    // and only the submenu
    await menubar.read('openMenu').should.equal('File')
    await the(file.highlighted).should.equal('Share')
    await pressKey('ArrowRight')
    await the(share.highlighted).should.equal('Email link')
    await pressKey('ArrowRight')
    // ArrowRight on a submenu’s item opens the next menu
    await menubar.read('openMenu').should.equal('Edit')
    await a11yAudit()
  })

  test('while a menu is open, the pointer opens the menu whose trigger it rests on', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    await menubar.menu('View').hoverTrigger()
    // not while every menu is closed
    await menubar.read('isOpen').should.be.false()
    await menubar.menu('File').open()
    await menubar.menu('View').hoverTrigger()
    await menubar.read('openMenu').should.equal('View')
    await menubar.isFocusedAt(menubar.menu('View').content).should.be.true()
    await menubar.menu('View').toggle()
    // a press on its trigger then closes it
    await menubar.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a press on another trigger, or outside, while a menu is open', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    await menubar.menu('File').open()
    await menubar.menu('Edit').toggle()
    // a touch on another trigger opens that one
    await menubar.read('openMenu').should.equal('Edit')
    await menubar.pressOutside()
    // a press outside closes it
    await menubar.read('isOpen').should.be.false()
    // focus stays where the user put it
    await menubar.isFocusedAt(menubar.trigger('Edit')).should.be.false()
    await a11yAudit()
  })

  test('selecting an item closes the menu and puts focus back on its trigger', async function () {
    const state = new State()
    await render(<template><Bar @state={{state}} /></template>)
    const menubar = new MenubarHarness()
    const file = menubar.menu('File')
    await file.openWithKeyboard()
    await pressKey('Enter')
    await the(state.selected).should.eql(['new-tab'])
    await menubar.read('isOpen').should.be.false()
    await menubar.isFocusedAt(file.trigger).should.be.true()

    const view = menubar.menu('View')
    await view.open()
    await the(view.role('Bookmarks Bar')).should.equal('menuitemcheckbox')
    await the(view.isChecked('Bookmarks Bar')).should.be.false()
    await view.select('Bookmarks Bar')
    await the(state.bookmarks).should.be.true()
    await view.open()
    await the(view.isChecked('Bookmarks Bar')).should.be.true()
    await the(view.isChecked('Benoit')).should.be.true()
    await view.select('Andy')
    await the(state.person).should.equal('andy')
    await a11yAudit()
  })

  test('uncontrolled: @defaultValue opens a menu at first, and @onValueChange hears each change', async function () {
    const state = new State()
    await render(
      <template>
        <Styles />
        <Menubar @defaultValue="b" @onValueChange={{state.setValue}} as |bar|>
          <bar.Menu @value="a" as |m|>
            <m.Trigger>A</m.Trigger>
            <m.Content class="mb-content"><m.Item>One</m.Item></m.Content>
          </bar.Menu>
          <bar.Menu @value="b" as |m|>
            <m.Trigger>B</m.Trigger>
            <m.Content class="mb-content"><m.Item>Two</m.Item></m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarHarness()
    await menubar.read('openMenu').should.equal('B')
    await menubar.menu('A').hoverTrigger()
    await menubar.read('openMenu').should.equal('A')
    await menubar.pressEscape()
    await the(state.changes).should.eql(['a', ''])
    await a11yAudit()
  })

  test('a menu without @value gets one of its own', async function () {
    await render(
      <template>
        <Styles />
        <Menubar as |bar|>
          <bar.Menu as |m|>
            <m.Trigger>A</m.Trigger>
            <m.Content class="mb-content"><m.Item>One</m.Item></m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarHarness()
    const a = menubar.menu('A')
    // a value of its own
    await the(Boolean(a.trigger.getAttribute('data-test-jn-value'))).should.be.true()
    await a.open()
    await the(a.isOpen).should.be.true()
    await a11yAudit()
  })

  test('your own element as a trigger, with the trigger modifier', async function () {
    await render(
      <template>
        <Styles />
        <Menubar as |bar|>
          <bar.Menu as |m|>
            <button class="mb-trigger" {{m.trigger}}>Mine</button>
            <m.Content class="mb-content"><m.Item>One</m.Item></m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarHarness()
    const mine = menubar.menu('Mine')
    await menubar.attributeOf(mine.trigger, 'role').should.equal('menuitem')
    await menubar.attributeOf(mine.trigger, 'type').should.equal('button')
    await mine.openWithKeyboard()
    await the(mine.highlighted).should.equal('One')
    await a11yAudit()
  })

  test('right to left, ArrowLeft goes to the next trigger and opens the next menu', async function () {
    const state = new State()
    await render(
      <template>
        <DirectionProvider @dir="rtl"><Bar @state={{state}} /></DirectionProvider>
      </template>,
    )
    const menubar = new MenubarHarness()
    await focus(menubar.trigger('File'))
    await pressKey('ArrowLeft')
    await menubar.read('focusedTrigger').should.equal('Edit')
    await menubar.menu('File').openWithKeyboard()
    await pressKey('ArrowLeft')
    await menubar.read('openMenu').should.equal('Edit')
    await pressKey('ArrowRight')
    await menubar.read('openMenu').should.equal('File')
    await pressKey('ArrowDown')
    await pressKey('ArrowDown')
    await pressKey('ArrowDown')
    await pressKey('ArrowLeft')
    const share = menubar.menu('File').sub('Share')
    // ArrowLeft opens a submenu right to left
    await the(share.isOpen).should.be.true()
    await the(share.side).should.equal('left')
    await settled()
    await a11yAudit()
  })
})
