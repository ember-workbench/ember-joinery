import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Calendar, Circle, Settings, Smile, User, Zap } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Command, CommandDialog, Icon } from '@ember-joinery/ember'
import { IconHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { CommandParts, PaletteHarness } from 'test-app/tests/helpers/harnesses/components/command'

/** Ends a dialog's entrance animation, so it is measured where it rests. */
function settle(element: Element | null): void {
  for (const animation of element?.getAnimations() ?? []) animation.finish()
}

function transparent(color: string): boolean {
  return color === 'rgba(0, 0, 0, 0)' || color === 'transparent'
}

class Open {
  @tracked open = false
  setOpen = (open: boolean) => (this.open = open)
}

module('Integration | components | command', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's parts, with their classes and data attributes", async function () {
    await render(
      <template>
        <Command @name="demo" class="max-w-sm" as |c|>
          <c.Input placeholder="Type a command or search..." />
          <c.List>
            <c.Empty>No results found.</c.Empty>
            <c.Group @heading="Suggestions">
              <c.Item><Icon @icon={{Calendar}} /><span>Calendar</span></c.Item>
              <c.Item @disabled={{true}}><Icon @icon={{Smile}} /><span>Search Emoji</span></c.Item>
            </c.Group>
            <c.Separator />
            <c.Group @heading="Settings">
              <c.Item>
                <Icon @icon={{User}} />
                <span>Profile</span>
                <c.Shortcut>⌘P</c.Shortcut>
              </c.Item>
            </c.Group>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts('demo')
    await command.classesOf('element').should.include('jn-command')
    // yours adds to it
    await command.classesOf('element').should.include('max-w-sm')
    await command.attributeOf('element', 'data-slot').should.equal('command')
    await command.attributeOf('element', 'cmdk-root').should.equal('')

    await command.classesOf('inputWrapper').should.include('jn-command-input-wrapper')
    await command.classesOf('inputGroup').should.include('jn-input-group')
    await command.classesOf('inputGroup').should.include('jn-command-input-group')
    await command.classesOf('inputGroup').should.include('group/input-group')
    await command.attributeOf('inputGroup', 'data-slot').should.equal('input-group')
    await command.attributeOf('inputGroup', 'role').should.equal('group')
    await command.classesOf('input').should.include('jn-command-input')
    await command.attributeOf('input', 'data-slot').should.equal('command-input')
    await command.attributeOf('input', 'placeholder').should.equal('Type a command or search...')
    await command.classesOf('addon').should.include('jn-input-group-addon')
    await command.classesOf('addon').should.include('jn-input-group-addon-align-inline-start')
    await command.attributeOf('addon', 'data-align').should.equal('inline-start')
    await command.classesOf('addonIcon').should.include('jn-command-input-icon')
    await command.classesOf('addonIcon').should.include('lucide')

    await command.classesOf('list').should.include('jn-command-list')
    await command.attributeOf('list', 'data-slot').should.equal('command-list')
    for (const element of command.groups) {
      await command.classesOf(element).should.include('jn-command-group')
      await command.attributeOf(element, 'data-slot').should.equal('command-group')
    }
    await command.classesOf(command.separators[0]!).should.include('jn-command-separator')
    await command.attributeOf(command.separators[0]!, 'data-slot').should.equal('command-separator')
    for (const item of command.items) {
      await command.classesOf(item).should.include('jn-command-item')
      await command.classesOf(item).should.include('group/command-item')
      await command.attributeOf(item, 'data-slot').should.equal('command-item')
      // each item ends in a check
      await command.locate(command.checkOf(item)).should.not.be.absent()
    }
    // values are their text, its spaces collapsed
    await command.read('itemValues').should.eql(['Calendar', 'Search Emoji', 'Profile ⌘P'])
    const shortcut = command.shortcutOf('Profile ⌘P')
    await command.classesOf(shortcut).should.include('jn-command-shortcut')
    await command.textOf(shortcut).should.equal('⌘P')

    await command.search('zzz')
    await command.classesOf('empty').should.include('jn-command-empty')
    await command.attributeOf('empty', 'data-slot').should.equal('command-empty')
    await a11yAudit()
  })

  test('its style sheet styles it, without Tailwind', async function () {
    await render(
      <template>
        <Command class="w-96" as |c|>
          <c.Input placeholder="Type a command or search..." />
          <c.List>
            <c.Empty>No results found.</c.Empty>
            <c.Group @heading="Suggestions">
              <c.Item><Icon @icon={{Calendar}} /><span>Calendar</span></c.Item>
              <c.Item @disabled={{true}}><Icon @icon={{Smile}} /><span>Search Emoji</span></c.Item>
            </c.Group>
            <c.Separator />
            <c.Group @heading="Settings">
              <c.Item>
                <Icon @icon={{Settings}} />
                <span>Settings</span>
                <c.Shortcut>⌘S</c.Shortcut>
              </c.Item>
            </c.Group>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.styleOf('element', 'display').should.equal('flex')
    await command.styleOf('element', 'flex-direction').should.equal('column')
    await command.styleOf('element', 'overflow').should.equal('hidden')
    // p-1
    await command.styleOf('element', 'padding-top').should.equal('4px')
    // rounded-xl!
    await command.styleOf('element', 'border-top-left-radius').should.equal('14px')
    // bg-popover
    await the(transparent(await command.styleOf('element', 'background-color'))).should.be.false()

    // p-1
    await command.styleOf('inputWrapper', 'padding-top').should.equal('4px')
    // pb-0
    await command.styleOf('inputWrapper', 'padding-bottom').should.equal('0px')
    await command.styleOf('inputGroup', 'display').should.equal('flex')
    // h-8!
    await command.styleOf('inputGroup', 'height').should.equal('32px')
    // rounded-lg!
    await command.styleOf('inputGroup', 'border-top-left-radius').should.equal('10px')
    const shadow = await command.styleOf('inputGroup', 'box-shadow')
    // shadow-none!: every shadow is empty
    await the(/\d+px [1-9]/.test(shadow)).should.be.false()
    // text-sm
    await command.styleOf('input', 'font-size').should.equal('14px')
    // ps-2!
    await command.styleOf('addon', 'padding-left').should.equal('8px')
    // order-first
    await command.styleOf('addon', 'order').should.equal('-9999')
    // size-4
    await command.styleOf('addonIcon', 'width').should.equal('16px')
    await command.styleOf('addonIcon', 'opacity').should.equal('0.5')
    const input = await command.boxOf('input')
    // the icon comes first
    await the((await command.boxOf('addonIcon')).left).should.be.below(input.left)

    // max-h-72
    await command.styleOf('list', 'max-height').should.equal('288px')
    await command.styleOf('list', 'overflow-y').should.equal('auto')

    const [suggestions] = command.groups
    // p-1
    await command.styleOf(suggestions!, 'padding-top').should.equal('4px')
    const heading = command.headingOf(suggestions!)
    // text-xs
    await command.styleOf(heading, 'font-size').should.equal('12px')
    // font-medium
    await command.styleOf(heading, 'font-weight').should.equal('500')
    // px-2
    await command.styleOf(heading, 'padding-left').should.equal('8px')
    // py-1.5
    await command.styleOf(heading, 'padding-top').should.equal('6px')

    const separator = command.separators[0]!
    // h-px
    await command.styleOf(separator, 'height').should.equal('1px')
    // -mx-1
    await command.styleOf(separator, 'margin-left').should.equal('-4px')
    // bg-border
    await the(transparent(await command.styleOf(separator, 'background-color'))).should.be.false()

    const calendar = command.item('Calendar')
    await command.styleOf(calendar, 'display').should.equal('flex')
    await command.styleOf(calendar, 'align-items').should.equal('center')
    // gap-2
    await command.styleOf(calendar, 'column-gap').should.equal('8px')
    // px-2
    await command.styleOf(calendar, 'padding-left').should.equal('8px')
    // py-1.5
    await command.styleOf(calendar, 'padding-top').should.equal('6px')
    // text-sm
    await command.styleOf(calendar, 'font-size').should.equal('14px')
    // rounded-sm
    await command.styleOf(calendar, 'border-top-left-radius').should.equal('6px')
    // the selected item is bg-muted
    await the(transparent(await command.styleOf(calendar, 'background-color'))).should.be.false()
    // size-4
    await command.styleOf(command.iconOf('Calendar'), 'width').should.equal('16px')
    // the check shows only when checked
    await command.styleOf(command.indicatorOf('Calendar'), 'opacity').should.equal('0')

    const disabled = command.item('Search Emoji')
    await command.styleOf(disabled, 'opacity').should.equal('0.5')
    await command.styleOf(disabled, 'pointer-events').should.equal('none')
    await the(transparent(await command.styleOf(disabled, 'background-color'))).should.be.true()

    // an item with a shortcut has no check
    await command.styleOf(command.indicatorOf('Settings ⌘S'), 'display').should.equal('none')
    const shortcut = command.shortcutOf('Settings ⌘S')
    // text-xs
    await command.styleOf(shortcut, 'font-size').should.equal('12px')
    // tracking-widest
    await command.styleOf(shortcut, 'letter-spacing').should.equal('1.2px')
    const margin = parseFloat(await command.styleOf(shortcut, 'margin-left'))
    // ms-auto pushes it to the end
    await the(margin).should.be.above(0)

    await command.search('zzz')
    // py-6
    await command.styleOf('empty', 'padding-top').should.equal('24px')
    await command.styleOf('empty', 'text-align').should.equal('center')
    await command.styleOf('empty', 'font-size').should.equal('14px')
    await a11yAudit()
  })

  test('it filters, ranks and chooses as the primitive does', async function () {
    const chosen: string[] = []
    const choose = (value: string) => chosen.push(value)
    await render(
      <template>
        <Command @onSelect={{choose}} as |c|>
          <c.Input placeholder="Type a command or search..." />
          <c.List>
            <c.Empty>No results found.</c.Empty>
            <c.Group @heading="Suggestions">
              <c.Item>Calendar</c.Item>
              <c.Item>Search Emoji</c.Item>
              <c.Item>Calculator</c.Item>
            </c.Group>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    await command.read('selected').should.equal('Calendar')
    await command.search('calc')
    await command.read('itemValues').should.eql(['Calculator'])
    await command.press('Enter')
    await the(chosen).should.eql(['Calculator'])
    await command.clear()
    await command.press('End')
    await command.read('selected').should.equal('Calculator')
    await command.read('status').should.equal('3 results')
    await a11yAudit()
  })

  test('the search icon and the check take icons of your own, and the addon focuses the input', async function () {
    await render(
      <template>
        <Command as |c|>
          <c.Input @searchIcon={{Zap}} aria-label="Search" />
          <c.List>
            <c.Item @checkIcon={{Circle}} data-checked="true">Apple</c.Item>
          </c.List>
        </Command>
      </template>,
    )
    const command = new CommandParts()
    const search = new IconHarness({ within: command.addon })
    await search.classesOf().should.include('jn-command-input-icon')
    // lucide's zap is drawn
    await the(command.addonIcon.innerHTML).should.include('path')
    const indicator = command.indicatorOf('Apple')
    // lucide's circle is drawn
    await command.locate(command.checkCircleOf('Apple')).should.not.be.absent()
    // group-data-[checked=true]: the check shows
    await command.styleOf(indicator, 'opacity').should.equal('1')

    await command.locate('addon').click()
    await command.read('hasFocus').should.be.true()
    await a11yAudit()
  })

  test('CommandDialog: a command a third of the way down the page, with no close button', async function () {
    const state = new Open()
    await render(
      <template>
        <button type="button" data-test-open {{on "click" (fn state.setOpen true)}}>Open Menu</button>
        <CommandDialog @open={{state.open}} @onOpenChange={{state.setOpen}} @name="palette">
          <Command as |c|>
            <c.Input placeholder="Type a command or search..." />
            <c.List>
              <c.Empty>No results found.</c.Empty>
              <c.Group @heading="Suggestions">
                <c.Item>Calendar</c.Item>
                <c.Item>Search Emoji</c.Item>
              </c.Group>
            </c.List>
          </Command>
        </CommandDialog>
      </template>,
    )
    const palette = new PaletteHarness('palette')
    await new FixtureHarness('open').locate().click()
    await palette.read('isOpen').should.be.true()
    const content = palette.content!
    settle(content)
    await palette.classesOf(content).should.include('jn-dialog-content')
    await palette.classesOf(content).should.include('jn-command-dialog')
    await palette.attributeOf(content, 'data-slot').should.equal('dialog-content')
    // upstream shows none
    await palette.read('closeButton').should.be.null()
    await palette.read('label').should.equal('Command Palette')
    await palette.read('descriptionText').should.equal('Search for a command to run...')
    // the header is sr-only
    await palette.styleOf('header', 'position').should.equal('absolute')
    await the((await palette.boxOf('header')).width).should.equal(1)

    const rect = await palette.boxOf(content)
    // top-1/3, translate-y-0
    await the(Math.abs(rect.top - window.innerHeight / 3)).should.not.be.above(1)
    // centred across the page
    await the(Math.abs(rect.left + rect.width / 2 - window.innerWidth / 2)).should.not.be.above(1)
    // p-0
    await palette.styleOf(content, 'padding-top').should.equal('0px')
    await palette.styleOf(content, 'overflow').should.equal('hidden')
    // rounded-xl!
    await palette.styleOf(content, 'border-top-left-radius').should.equal('14px')
    const calendar = palette.command.item('Calendar')
    // in a dialog, items are rounded-lg
    await palette.styleOf(calendar, 'border-top-left-radius').should.equal('10px')
    // focus is in the search box
    await palette.command.read('hasFocus').should.be.true()
    await a11yAudit()

    await palette.command.search('emoji')
    await palette.pressEscape()
    await the(state.open).should.be.false()
    await new FixtureHarness('open').isFocusedAt().should.be.true()
  })

  test('CommandDialog: @hotkey, @title, @description and @showCloseButton', async function () {
    await render(
      <template>
        <CommandDialog
          @hotkey="mod+j"
          @title="Palette"
          @description="Run something"
          @showCloseButton={{true}}
          @closeLabel="Dismiss"
          as |d|
        >
          <Command @onSelect={{fn d.setOpen false}} as |c|>
            <c.Input aria-label="Search" />
            <c.List><c.Item>Calendar</c.Item></c.List>
          </Command>
        </CommandDialog>
      </template>,
    )
    const palette = new PaletteHarness()
    await palette.pressHotkey('mod+j')
    await palette.read('isOpen').should.be.true()
    await palette.read('label').should.equal('Palette')
    await palette.read('descriptionText').should.equal('Run something')
    await palette.textOf('closeButton').should.equal('Dismiss')
    await a11yAudit()

    await palette.command.press('Enter')
    // choosing closes it
    await palette.read('isOpen').should.be.false()
    await palette.pressHotkey('mod+j')
    await palette.close()
    // the close button closes it
    await palette.read('isOpen').should.be.false()
  })

  test('RTL: the icon starts the input, and shortcuts end the items, on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Command class="w-96" as |c|>
            <c.Input placeholder="اكتب أمرًا أو ابحث..." />
            <c.List @label="اقتراحات">
              <c.Item>
                <Icon @icon={{User}} />
                <span>الملف الشخصي</span>
                <c.Shortcut>⌘P</c.Shortcut>
              </c.Item>
            </c.List>
          </Command>
        </DirectionProvider>
      </template>,
    )
    const command = new CommandParts()
    // ps-2 is on the right
    await command.styleOf('addon', 'padding-right').should.equal('8px')
    const input = await command.boxOf('input')
    // the icon is at the right, where the line starts
    await the((await command.boxOf('addon')).left).should.be.above(input.left)
    const item = command.items[0]!
    const label = await command.boxOf(command.labelOf(item))
    const shortcut = await command.boxOf(command.shortcutOf(command.itemValues[0]!))
    // the shortcut is at the left, where the line ends
    await the(shortcut.left).should.be.below(label.left)
    await a11yAudit()
  })
})
