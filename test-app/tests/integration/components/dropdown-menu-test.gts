import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { fn } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LogOut, User } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, DropdownMenu, Icon } from '@ember-joinery/ember'
import { ButtonHarness, pressKey, the } from '@ember-joinery/test-support'
import { Menu } from 'test-app/tests/helpers/harnesses/components/dropdown-menu'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

const rect = (element: Element) => element.getBoundingClientRect()

/** The colour a token resolves to, as computed styles report colours. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.body.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

/** Ends the content's entry animation, so its computed style is the resting one. */
function finishAnimations(element: Element) {
  for (const animation of element.getAnimations({ subtree: true })) animation.finish()
}

class State {
  @tracked statusBar = true
  @tracked position = 'bottom'
  setStatusBar = (checked: boolean) => (this.statusBar = checked)
  setPosition = (value: string) => (this.position = value)
}

class Placement {
  @tracked placement: 'top-end' | 'top' = 'top-end'
  @tracked align: 'start' | undefined = undefined
}

module('Integration | components | dropdown-menu', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream’s classes and slots, with a Button of your own as the trigger', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu @name="account" as |m|>
          <Button @variant="outline" {{m.trigger}}>Open</Button>
          <m.Content>
            <m.Group>
              <m.Label>My Account</m.Label>
              <m.Item>Profile <m.Shortcut>⇧⌘P</m.Shortcut></m.Item>
            </m.Group>
            <m.Separator />
            <m.CheckboxItem @checked={{state.statusBar}} @onCheckedChange={{state.setStatusBar}}>
              Status Bar
            </m.CheckboxItem>
            <m.RadioGroup @value={{state.position}} @onValueChange={{state.setPosition}} as |g|>
              <g.Item @value="top">Top</g.Item>
              <g.Item @value="bottom">Bottom</g.Item>
            </m.RadioGroup>
            <m.Sub as |s|>
              <s.Trigger>Invite users</s.Trigger>
              <m.Portal>
                <s.Content><m.Item>Email</m.Item></s.Content>
              </m.Portal>
            </m.Sub>
            <m.Item @variant="destructive">Log out</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new Menu('account')
    const button = new ButtonHarness()
    // the Button is the trigger
    await menu.read('trigger').should.equal(button.element)
    // it keeps its own slot, as upstream’s asChild does
    await menu.attributeOf('trigger', 'data-slot').should.equal('button')
    await menu.attributeOf('trigger', 'aria-haspopup').should.equal('menu')

    await menu.open()
    await menu.classesOf('content').should.include('jn-dropdown-menu-content')
    await menu.classesOf('content').should.include('jn-menu-target')
    // shadcn’s default menu colour drops it
    await menu.classesOf('content').should.not.include('jn-menu-translucent')
    await menu.attributeOf('content', 'data-slot').should.equal('dropdown-menu-content')
    await menu.attributeOf('content', 'data-side').should.equal('bottom')
    await menu.attributeOf('content', 'data-align').should.equal('start')
    await menu.locate(menu.slot('dropdown-menu-group')).should.not.be.absent()
    await menu.classesOf(menu.slot('dropdown-menu-label')).should.include('jn-dropdown-menu-label')
    const profile = menu.item('Profile')
    await menu.classesOf(profile).should.include('jn-dropdown-menu-item')
    await menu.classesOf(profile).should.include('group/dropdown-menu-item')
    await menu.attributeOf(profile, 'data-slot').should.equal('dropdown-menu-item')
    await menu.attributeOf(profile, 'data-variant').should.equal('default')
    await menu.attributeOf(profile, 'data-inset').should.be.null()
    const shortcut = menu.shortcutOf('Profile')
    await menu.classesOf(shortcut).should.include('jn-dropdown-menu-shortcut')
    await menu.textOf(shortcut).should.equal('⇧⌘P')
    await menu.read('shortcut', 'Profile').should.equal('⇧⌘P')
    await menu
      .classesOf(menu.slot('dropdown-menu-separator'))
      .should.include('jn-dropdown-menu-separator')
    await menu.classesOf(menu.item('Status Bar')).should.include('jn-dropdown-menu-checkbox-item')
    await menu
      .attributeOf(menu.item('Status Bar'), 'data-slot')
      .should.equal('dropdown-menu-checkbox-item')
    await menu
      .classesOf(menu.checkboxIndicatorOf('Status Bar'))
      .should.include('jn-dropdown-menu-item-indicator')
    // a check mark while checked
    await menu.locate(menu.checkMarkOf('Status Bar')).should.not.be.absent()
    await menu.attributeOf(menu.slot('dropdown-menu-radio-group'), 'role').should.equal('group')
    await menu.classesOf(menu.item('Bottom')).should.include('jn-dropdown-menu-radio-item')
    // the checked radio item has the mark
    await menu.locate(menu.radioMarkOf('Bottom')).should.not.be.absent()
    await menu.locate(menu.radioMarkOf('Top')).should.be.absent()
    await menu.classesOf(menu.item('Invite users')).should.include('jn-dropdown-menu-sub-trigger')
    await menu
      .attributeOf(menu.item('Invite users'), 'data-slot')
      .should.equal('dropdown-menu-sub-trigger')
    // its chevron
    await menu.locate(menu.chevronOf('Invite users')).should.not.be.absent()
    await menu.read('variant', 'Log out').should.equal('destructive')
    await a11yAudit()

    const sub = menu.sub('Invite users')
    await sub.open()
    await menu.classesOf(sub.content).should.include('jn-dropdown-menu-sub-content')
    await menu.classesOf(sub.content).should.include('jn-menu-target')
    await menu.attributeOf(sub.content, 'data-slot').should.equal('dropdown-menu-sub-content')
    await a11yAudit()
  })

  test('its style sheet sizes, colours and places it, without Tailwind', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 200px">
          <DropdownMenu @defaultOpen={{true}} as |m|>
            <m.Trigger style="width: 100px">Open</m.Trigger>
            <m.Content>
              <m.Label>My Account</m.Label>
              <m.Item><Icon @icon={{User}} />Profile<m.Shortcut>⌘P</m.Shortcut></m.Item>
              <m.Item @inset={{true}}>Inset</m.Item>
              <m.Item @disabled={{true}}>API</m.Item>
              <m.Separator />
              <m.CheckboxItem @checked={{true}}>Status Bar</m.CheckboxItem>
              <m.Sub as |s|>
                <s.Trigger>More</s.Trigger>
                <s.Content><m.Item>Email</m.Item></s.Content>
              </m.Sub>
              <m.Item @variant="destructive"><Icon @icon={{LogOut}} />Log out</m.Item>
            </m.Content>
          </DropdownMenu>
        </div>
      </template>,
    )
    const menu = new Menu()
    const content = menu.content!
    finishAnimations(content)
    // min-w-32
    await menu.styleOf('content', 'min-width').should.equal('128px')
    // p-1
    await menu.styleOf('content', 'padding-top').should.equal('4px')
    // rounded-lg
    await menu.styleOf('content', 'border-top-left-radius').should.equal('10px')
    // bg-popover
    await menu.styleOf('content', 'background-color').should.equal(token('--popover'))
    // text-popover-foreground
    await menu.styleOf('content', 'color').should.equal(token('--popover-foreground'))
    // shadow-md and its ring
    await menu.styleOf('content', 'box-shadow').should.not.equal('none')
    // it scrolls when it must
    await menu.styleOf('content', 'overflow-y').should.equal('auto')
    // no taller than the room below the trigger
    await the(px(await menu.styleOf('content', 'max-height'))).should.be.above(0)
    // from Radix’s custom property
    await the(Boolean(await menu.styleOf('content', 'transform-origin'))).should.be.true()
    // min-w-32, when its trigger is narrower
    await the(rect(content).width).should.equal(128)

    const t = rect(menu.trigger)
    const c = rect(content)
    // 4px below its trigger
    await the(Math.abs(c.top - (t.bottom + 4))).should.not.be.above(1)
    // lined up with its start
    await the(Math.abs(c.left - t.left)).should.not.be.above(1)

    const label = menu.slot('dropdown-menu-label')
    // the label is text-xs
    await the(px(await menu.styleOf(label, 'font-size'))).should.equal(12)
    // font-medium
    await menu.styleOf(label, 'font-weight').should.equal('500')
    await menu.styleOf(label, 'color').should.equal(token('--muted-foreground'))

    const item = menu.item('Profile')
    await menu.styleOf(item, 'display').should.equal('flex')
    await menu.styleOf(item, 'align-items').should.equal('center')
    // text-sm
    await the(px(await menu.styleOf(item, 'font-size'))).should.equal(14)
    // px-1.5
    await menu.styleOf(item, 'padding-inline-start').should.equal('6px')
    // py-1
    await menu.styleOf(item, 'padding-top').should.equal('4px')
    // gap-1.5
    await menu.styleOf(item, 'column-gap').should.equal('6px')
    // rounded-md
    await menu.styleOf(item, 'border-top-left-radius').should.equal('8px')
    // select-none
    await menu.styleOf(item, 'user-select').should.equal('none')
    // its icon is size-4
    await menu.styleOf(menu.iconOf('Profile'), 'width').should.equal('16px')
    // @inset is ps-7
    await menu.styleOf(menu.item('Inset'), 'padding-inline-start').should.equal('28px')
    // as React renders it
    await menu.attributeOf(menu.item('Inset'), 'data-inset').should.equal('true')
    // a disabled item is faded
    await menu.styleOf(menu.item('API'), 'opacity').should.equal('0.5')
    await menu.styleOf(menu.item('API'), 'pointer-events').should.equal('none')

    const shortcut = menu.shortcutOf('Profile')!
    // the shortcut is text-xs
    await the(px(await menu.styleOf(shortcut, 'font-size'))).should.equal(12)
    // at the item’s end (ms-auto)
    await the(
      Math.abs(rect(shortcut).right - (rect(menu.item('Profile')).right - 6)),
    ).should.not.be.above(1)

    const separator = menu.slot('dropdown-menu-separator')
    await menu.styleOf(separator, 'height').should.equal('1px')
    await menu.styleOf(separator, 'background-color').should.equal(token('--border'))

    const checkbox = menu.item('Status Bar')
    // room for the check: pe-8
    await menu.styleOf(checkbox, 'padding-inline-end').should.equal('32px')
    const indicator = menu.checkboxIndicatorOf('Status Bar')!
    await menu.styleOf(indicator, 'position').should.equal('absolute')
    // the check at the end: end-2
    await the(Math.abs(rect(indicator).right - (rect(checkbox).right - 8))).should.not.be.above(1)

    // a destructive item is red
    await menu.styleOf(menu.item('Log out'), 'color').should.equal(token('--destructive'))

    const chevron = menu.chevronOf('More')!
    // the chevron at the end (ms-auto)
    await the(
      Math.abs(rect(chevron).right - (rect(menu.item('More')).right - 6)),
    ).should.not.be.above(1)
    await menu.sub('More').open()
    const subContent = menu.sub('More').content!
    finishAnimations(subContent)
    // min-w-[96px]
    await menu.styleOf(subContent, 'min-width').should.equal('96px')
    // shadow-lg
    await menu.styleOf(subContent, 'box-shadow').should.not.equal('none')
    await a11yAudit()
  })

  test('the keyboard and the pointer, with upstream’s look for the focused item', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Open</m.Trigger>
          <m.Content>
            <m.Item>Profile <m.Shortcut>⌘P</m.Shortcut></m.Item>
            <m.Item>Billing</m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new Menu()
    await menu.openWithKeyboard()
    await menu.read('highlighted').should.equal('Profile')
    // focus:bg-accent
    await menu.styleOf(menu.item('Profile'), 'background-color').should.equal(token('--accent'))
    // the focused item’s shortcut turns too
    await menu
      .styleOf(menu.shortcutOf('Profile'), 'color')
      .should.equal(token('--accent-foreground'))
    await pressKey('ArrowDown')
    await menu.read('highlighted').should.equal('Billing')
    await menu.hover('Profile')
    await menu.read('highlighted').should.equal('Profile')
    await menu.select('Profile')
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('right to left: the content lines up with the trigger’s right, and the chevron turns', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 400px">
          <DirectionProvider @dir="rtl">
            <DropdownMenu @defaultOpen={{true}} as |m|>
              <m.Trigger style="width: 400px">فتح</m.Trigger>
              <m.Content>
                <m.Item @inset={{true}}>الملف الشخصي</m.Item>
                <m.Sub as |s|>
                  <s.Trigger>المزيد</s.Trigger>
                  <s.Content><m.Item>البريد</m.Item></s.Content>
                </m.Sub>
              </m.Content>
            </DropdownMenu>
          </DirectionProvider>
        </div>
      </template>,
    )
    const menu = new Menu()
    const content = menu.content!
    finishAnimations(content)
    // @align="start" is the right edge
    await the(Math.abs(rect(content).right - rect(menu.trigger).right)).should.not.be.above(1)
    // The test container is drawn at half size; the trigger's box is what the content matches.
    // as wide as its trigger
    await the(rect(content).width).should.equal(rect(menu.trigger).width)
    // ps-7 is on the right
    await menu.styleOf(menu.item('الملف الشخصي'), 'padding-right').should.equal('28px')
    const chevron = menu.chevronOf('المزيد')!
    // the chevron points left
    await menu.styleOf(chevron, 'rotate').should.equal('180deg')
    // at the item’s end, on the left
    await the(
      Math.abs(rect(chevron).left - (rect(menu.item('المزيد')).left + 6)),
    ).should.not.be.above(1)
    await menu.sub('المزيد').openWithKeyboard()
    await the(menu.sub('المزيد').side).should.equal('left')
    await a11yAudit()
  })

  test('a @placement on the menu, ember-primitives’ argument, places it, its alignment too', async function () {
    const placement = new Placement()
    await render(
      <template>
        <div style="position: fixed; top: 300px; left: 200px">
          <DropdownMenu @defaultOpen={{true}} @placement={{placement.placement}} as |m|>
            <m.Trigger style="width: 300px">Open</m.Trigger>
            <m.Content @align={{placement.align}} style="width: 100px">
              <m.Item>Profile</m.Item>
            </m.Content>
          </DropdownMenu>
        </div>
      </template>,
    )
    const menu = new Menu()
    const content = menu.content!
    finishAnimations(content)
    await menu.read('side').should.equal('top')
    // top-end: the look’s start stands aside
    await menu.read('align').should.equal('end')
    // the right edges
    await the(Math.abs(rect(content).right - rect(menu.trigger).right)).should.not.be.above(1)
    // 4px above
    await the(Math.abs(rect(content).bottom - (rect(menu.trigger).top - 4))).should.not.be.above(1)

    placement.placement = 'top'
    await settled()
    finishAnimations(content)
    // top: centred
    await menu.read('align').should.equal('center')
    const middle = (box: DOMRect) => box.left + box.width / 2
    await the(Math.abs(middle(rect(content)) - middle(rect(menu.trigger)))).should.not.be.above(1)

    placement.align = 'start'
    await settled()
    // the side is still the placement’s
    await menu.read('side').should.equal('top')
    // and the Content’s @align wins
    await menu.read('align').should.equal('start')
    await a11yAudit()
  })

  test('the item modifier styles your own element as an item', async function () {
    const selected: string[] = []
    const select = (name: string) => selected.push(name)
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Open</m.Trigger>
          <m.Content>
            <a href="#profile" {{m.item onSelect=(fn select "profile")}}>Profile</a>
            <a href="#delete" {{m.item variant="destructive" inset=true}}>Delete</a>
            <m.LinkItem @href="#billing">Billing</m.LinkItem>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new Menu()
    await menu.open()
    await menu.classesOf(menu.item('Profile')).should.include('jn-dropdown-menu-item')
    await menu.attributeOf(menu.item('Profile'), 'data-slot').should.equal('dropdown-menu-item')
    await menu.attributeOf(menu.item('Profile'), 'data-variant').should.equal('default')
    await menu.attributeOf(menu.item('Delete'), 'data-variant').should.equal('destructive')
    await menu.attributeOf(menu.item('Delete'), 'data-inset').should.equal('true')
    // styled as an item
    await menu.styleOf(menu.item('Profile'), 'display').should.equal('flex')
    await menu.classesOf(menu.item('Billing')).should.include('jn-dropdown-menu-item')
    await menu.tagNameOf(menu.item('Billing')).should.equal('a')
    await a11yAudit()
    await menu.select('Profile')
    await the(selected).should.eql(['profile'])
    await a11yAudit()
  })

  test('a checkbox item’s, a sub trigger’s and a radio item’s modifiers render what their parts do', async function () {
    const state = new State()
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Open</m.Trigger>
          <m.Content>
            <m.CheckboxItem
              @checked={{state.statusBar}}
              @onCheckedChange={{state.setStatusBar}}
              @inset={{true}}
            >Status Bar</m.CheckboxItem>
            <a
              href="#panel"
              data-case="modifier"
              {{m.checkboxItem
                checked=state.statusBar
                onCheckedChange=state.setStatusBar
                inset=true
              }}
            >Panel</a>
            <m.Sub as |s|>
              <s.Trigger>Invite users</s.Trigger>
              <s.Content><m.Item>Email</m.Item></s.Content>
            </m.Sub>
            <m.Sub as |s|>
              <a href="#share" data-case="modifier" {{s.trigger}}>Share</a>
              <s.Content><m.Item>Message</m.Item></s.Content>
            </m.Sub>
            <m.RadioGroup @value={{state.position}} @onValueChange={{state.setPosition}} as |g|>
              <g.Item @value="top">Top</g.Item>
              <a href="#right" data-case="modifier" {{g.item value="right"}}>Right</a>
            </m.RadioGroup>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new Menu()
    await menu.open()
    // What an item renders, but for what is its own: its id, its href, and what it controls.
    const renders = (label: string) => {
      const { classes, attributes } = rendering(menu.item(label))
      for (const own of ['id', 'aria-controls', 'href']) delete attributes[own]
      return { classes, attributes }
    }
    // a checkbox item, checked
    await the(renders('Panel')).should.eql(renders('Status Bar'))
    // styled as one
    await menu.styleOf(menu.item('Panel'), 'display').should.equal('flex')
    await menu.read('isChecked', 'Panel').should.be.true()
    await a11yAudit()
    await menu.select('Panel')
    // it toggles as the CheckboxItem does
    await the(state.statusBar).should.be.false()
    await menu.open()
    await menu.read('isChecked', 'Panel').should.be.false()
    // and unchecked
    await the(renders('Panel')).should.eql(renders('Status Bar'))

    // a sub trigger
    await the(renders('Share')).should.eql(renders('Invite users'))
    const radio = rendering(menu.item('Right'))
    delete radio.attributes['href']
    radio.attributes['data-test-jn-value'] = 'top'
    // a radio item
    await the(radio).should.eql(rendering(menu.item('Top')))
    await menu.classesOf(menu.item('Right')).should.include('jn-dropdown-menu-radio-item')
    await menu.select('Right')
    await the(state.position).should.equal('right')
    await a11yAudit()
  })

  test('the shortcut takes @as, as every part does', async function () {
    await render(
      <template>
        <DropdownMenu as |m|>
          <m.Trigger>Open</m.Trigger>
          <m.Content>
            <m.Item>Profile <m.Shortcut @as="kbd">⌘P</m.Shortcut></m.Item>
            <m.Item>Billing <m.Shortcut>⌘B</m.Shortcut></m.Item>
          </m.Content>
        </DropdownMenu>
      </template>,
    )
    const menu = new Menu()
    await menu.open()
    await menu.tagNameOf(menu.shortcutPartOf('Profile')).should.equal('kbd')
    await menu.classesOf(menu.shortcutPartOf('Profile')).should.include('jn-dropdown-menu-shortcut')
    await menu
      .attributeOf(menu.shortcutPartOf('Profile'), 'data-slot')
      .should.equal('dropdown-menu-shortcut')
    // a span unless @as says otherwise
    await menu.tagNameOf(menu.shortcutPartOf('Billing')).should.equal('span')
    // still text-xs
    await menu.styleOf(menu.shortcutPartOf('Profile'), 'font-size').should.equal('12px')
    // the harness reads it
    await menu.read('shortcut', 'Profile').should.equal('⌘P')
    // and leaves it out of the item’s text
    await menu.read('items').should.eql(['Profile', 'Billing'])
    await a11yAudit()
  })
})
