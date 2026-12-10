import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { File, Trash } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Icon, Menubar } from '@ember-joinery/ember'
import { pressKey, the } from '@ember-joinery/test-support'
import { MenubarPartsHarness } from 'test-app/tests/helpers/harnesses/components/menubar'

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
  @tracked bookmarks = false
  @tracked person = 'benoit'
  setBookmarks = (checked: boolean) => (this.bookmarks = checked)
  setPerson = (person: string) => (this.person = person)
}

module('Integration | components | menubar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream’s classes and slots', async function () {
    const state = new State()
    await render(
      <template>
        <Menubar @name="app" as |bar|>
          <bar.Menu as |m|>
            <m.Trigger>File</m.Trigger>
            <m.Content>
              <m.Group>
                <m.Label>Tabs</m.Label>
                <m.Item>New Tab <m.Shortcut>⌘T</m.Shortcut></m.Item>
              </m.Group>
              <m.Separator />
              <m.CheckboxItem
                @checked={{state.bookmarks}}
                @onCheckedChange={{state.setBookmarks}}
              >Bookmarks Bar</m.CheckboxItem>
              <m.RadioGroup @value={{state.person}} @onValueChange={{state.setPerson}} as |g|>
                <g.Item @value="andy">Andy</g.Item>
                <g.Item @value="benoit">Benoit</g.Item>
              </m.RadioGroup>
              <m.Sub as |s|>
                <s.Trigger>Share</s.Trigger>
                <m.Portal>
                  <s.Content><m.Item>Email link</m.Item></s.Content>
                </m.Portal>
              </m.Sub>
              <m.Item @variant="destructive">Delete</m.Item>
            </m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarPartsHarness('app')
    await menubar.classesOf('element').should.include('jn-menubar')
    await menubar.attributeOf('element', 'data-slot').should.equal('menubar')
    const file = menubar.menu('File')
    await menubar.classesOf(file.trigger).should.include('jn-menubar-trigger')
    await menubar.attributeOf(file.trigger, 'data-slot').should.equal('menubar-trigger')
    await file.open()
    const content = file.content!
    await menubar.classesOf(content).should.include('jn-menubar-content')
    await menubar.classesOf(content).should.include('jn-menu-target')
    // shadcn’s default menu colour drops it
    await menubar.classesOf(content).should.not.include('jn-menu-translucent')
    await menubar.attributeOf(content, 'data-slot').should.equal('menubar-content')
    await menubar.attributeOf(content, 'data-side').should.equal('bottom')
    await menubar.attributeOf(content, 'data-align').should.equal('start')
    await menubar.attributeOf(menubar.slot(content, 'menubar-group'), 'role').should.equal('group')
    await menubar
      .classesOf(menubar.slot(content, 'menubar-label'))
      .should.include('jn-menubar-label')
    await menubar.classesOf(file.item('New Tab')).should.include('jn-menubar-item')
    await menubar.classesOf(file.item('New Tab')).should.include('group/menubar-item')
    await menubar.attributeOf(file.item('New Tab'), 'data-slot').should.equal('menubar-item')
    await menubar.attributeOf(file.item('New Tab'), 'data-variant').should.equal('default')
    await menubar
      .classesOf(menubar.slot(file.item('New Tab'), 'menubar-shortcut'))
      .should.include('jn-menubar-shortcut')
    await the(file.shortcut('New Tab')).should.equal('⌘T')
    await menubar
      .classesOf(menubar.slot(content, 'menubar-separator'))
      .should.include('jn-menubar-separator')
    await menubar.classesOf(file.item('Bookmarks Bar')).should.include('jn-menubar-checkbox-item')
    await menubar
      .attributeOf(file.item('Bookmarks Bar'), 'data-slot')
      .should.equal('menubar-checkbox-item')
    const check = menubar.checkIndicatorOf(file.item('Bookmarks Bar'))
    // as upstream’s, its indicator has no slot
    await menubar.attributeOf(check, 'data-slot').should.be.null()
    await menubar.locate(menubar.slot(content, 'menubar-radio-group')).should.not.be.absent()
    await menubar.classesOf(file.item('Benoit')).should.include('jn-menubar-radio-item')
    await menubar.locate(menubar.radioIconOf(file.item('Benoit'))).should.not.be.absent()
    await menubar.classesOf(file.item('Share')).should.include('jn-menubar-sub-trigger')
    await menubar.attributeOf(file.item('Share'), 'data-slot').should.equal('menubar-sub-trigger')
    // upstream sizes the menubar’s chevron with a class
    await menubar.classesOf(menubar.chevronOf(file.item('Share'))).should.include('jn-size-4')
    await the(file.variant('Delete')).should.equal('destructive')
    await a11yAudit()

    const share = file.sub('Share')
    await share.open()
    await menubar.classesOf(share.content).should.include('jn-menubar-sub-content')
    await menubar.classesOf(share.content).should.include('jn-menu-target')
    await menubar.attributeOf(share.content, 'data-slot').should.equal('menubar-sub-content')
    await a11yAudit()
  })

  test('its style sheet sizes, colours and places it, without Tailwind', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 200px">
          <Menubar @defaultValue="file" as |bar|>
            <bar.Menu @value="file" as |m|>
              <m.Trigger>File</m.Trigger>
              <m.Content>
                <m.Label>Files</m.Label>
                <m.Item><Icon @icon={{File}} />New File<m.Shortcut>⌘N</m.Shortcut></m.Item>
                <m.Item @inset={{true}}>Reload</m.Item>
                <m.Item @disabled={{true}}>Force Reload</m.Item>
                <m.Separator />
                <m.CheckboxItem @checked={{true}}>Full URLs</m.CheckboxItem>
                <m.Sub as |s|>
                  <s.Trigger>Share</s.Trigger>
                  <s.Content><m.Item>Email link</m.Item></s.Content>
                </m.Sub>
                <m.Item @variant="destructive"><Icon @icon={{Trash}} />Delete</m.Item>
              </m.Content>
            </bar.Menu>
            <bar.Menu as |m|>
              <m.Trigger>Edit</m.Trigger>
              <m.Content><m.Item>Undo</m.Item></m.Content>
            </bar.Menu>
          </Menubar>
        </div>
      </template>,
    )
    const menubar = new MenubarPartsHarness()
    const bar = getComputedStyle(menubar.element)
    // flex
    await the(bar.display).should.equal('flex')
    // items-center
    await the(bar.alignItems).should.equal('center')
    // h-8
    await the(bar.height).should.equal('32px')
    // p-[3px]
    await the(bar.paddingTop).should.equal('3px')
    // border
    await the(bar.borderTopWidth).should.equal('1px')
    // rounded-lg
    await the(bar.borderTopLeftRadius).should.equal('10px')
    // gap-0.5
    await the(bar.columnGap).should.equal('2px')

    const file = menubar.menu('File')
    const trigger = getComputedStyle(file.trigger)
    // px-1.5
    await the(trigger.paddingInlineStart).should.equal('6px')
    // py-[2px]
    await the(trigger.paddingTop).should.equal('2px')
    // text-sm
    await the(px(trigger.fontSize)).should.equal(14)
    // font-medium
    await the(trigger.fontWeight).should.equal('500')
    // select-none
    await the(trigger.userSelect).should.equal('none')
    // aria-expanded:bg-muted
    await the(trigger.backgroundColor).should.equal(token('--muted'))

    const content = file.content!
    finishAnimations(content)
    const style = getComputedStyle(content)
    // min-w-36
    await the(style.minWidth).should.equal('144px')
    // p-1
    await the(style.paddingTop).should.equal('4px')
    // rounded-lg
    await the(style.borderTopLeftRadius).should.equal('10px')
    // bg-popover
    await the(style.backgroundColor).should.equal(token('--popover'))
    // shadow-md and its ring
    await the(style.boxShadow).should.not.equal('none')
    await the(style.overflow).should.equal('hidden')
    const t = rect(file.trigger)
    const c = rect(content)
    // 8px below its trigger
    await the(Math.abs(c.top - (t.bottom + 8)) <= 1).should.be.true()
    // 4px before its start
    await the(Math.abs(c.left - (t.left - 4)) <= 1).should.be.true()

    const label = getComputedStyle(menubar.slot(content, 'menubar-label')!)
    // the label is text-sm
    await the(px(label.fontSize)).should.equal(14)
    // font-medium
    await the(label.fontWeight).should.equal('500')

    const item = getComputedStyle(file.item('New File'))
    await the(item.display).should.equal('flex')
    // px-1.5
    await the(item.paddingInlineStart).should.equal('6px')
    // py-1
    await the(item.paddingTop).should.equal('4px')
    // gap-1.5
    await the(item.columnGap).should.equal('6px')
    // rounded-md
    await the(item.borderTopLeftRadius).should.equal('8px')
    // its icon is size-4
    await menubar.styleOf(menubar.iconOf(file.item('New File')), 'width').should.equal('16px')
    // ps-7
    await the(getComputedStyle(file.item('Reload')).paddingInlineStart).should.equal('28px')
    await the(getComputedStyle(file.item('Force Reload')).opacity).should.equal('0.5')
    const shortcut = menubar.slot(file.item('New File'), 'menubar-shortcut')!
    // text-xs
    await the(px(getComputedStyle(shortcut).fontSize)).should.equal(12)
    // at the item’s end (ms-auto)
    await the(
      Math.abs(rect(shortcut).right - (rect(file.item('New File')).right - 6)) <= 1,
    ).should.be.true()
    const separator = getComputedStyle(menubar.slot(content, 'menubar-separator')!)
    await the(separator.height).should.equal('1px')
    // my-1
    await the(separator.marginTop).should.equal('4px')
    await the(separator.backgroundColor).should.equal(token('--border'))

    const checkbox = file.item('Full URLs')
    // ps-7
    await the(getComputedStyle(checkbox).paddingInlineStart).should.equal('28px')
    const indicator = menubar.checkIndicatorOf(checkbox)!
    await the(getComputedStyle(indicator).position).should.equal('absolute')
    // the check at the start: start-1.5
    await the(Math.abs(rect(indicator).left - (rect(checkbox).left + 6)) <= 1).should.be.true()
    // size-4
    await the(rect(indicator).width).should.equal(16)

    await the(getComputedStyle(file.item('Delete')).color).should.equal(token('--destructive'))
    const chevron = menubar.chevronOf(file.item('Share'))!
    // size-4
    await the(rect(chevron).width).should.equal(16)
    // the chevron at the end (ms-auto)
    await the(
      Math.abs(rect(chevron).right - (rect(file.item('Share')).right - 6)) <= 1,
    ).should.be.true()
    await file.sub('Share').open()
    const sub = file.sub('Share').content!
    finishAnimations(sub)
    // min-w-32
    await the(getComputedStyle(sub).minWidth).should.equal('128px')
    await a11yAudit()
  })

  test('the keyboard, with upstream’s look for the focused item', async function () {
    await render(
      <template>
        <Menubar as |bar|>
          <bar.Menu as |m|>
            <m.Trigger>File</m.Trigger>
            <m.Content>
              <m.Item>New Tab <m.Shortcut>⌘T</m.Shortcut></m.Item>
              <m.Item>New Window</m.Item>
            </m.Content>
          </bar.Menu>
          <bar.Menu as |m|>
            <m.Trigger>Edit</m.Trigger>
            <m.Content><m.Item>Undo</m.Item></m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarPartsHarness()
    const file = menubar.menu('File')
    await file.openWithKeyboard()
    await the(file.highlighted).should.equal('New Tab')
    const item = file.item('New Tab')
    // focus:bg-accent
    await the(getComputedStyle(item).backgroundColor).should.equal(token('--accent'))
    // its shortcut turns too
    await menubar
      .styleOf(menubar.slot(item, 'menubar-shortcut'), 'color')
      .should.equal(token('--accent-foreground'))
    await pressKey('ArrowRight')
    await menubar.read('openMenu').should.equal('Edit')
    await menubar.pressEscape()
    await menubar.isFocusedAt(menubar.trigger('Edit')).should.be.true()
    await a11yAudit()
  })

  test('right to left: the content lines up with the trigger’s right, and the chevron turns', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 400px">
          <DirectionProvider @dir="rtl">
            <Menubar @defaultValue="file" as |bar|>
              <bar.Menu @value="file" as |m|>
                <m.Trigger>ملف</m.Trigger>
                <m.Content>
                  <m.Item @inset={{true}}>إعادة تحميل</m.Item>
                  <m.CheckboxItem @checked={{true}}>عناوين URL الكاملة</m.CheckboxItem>
                  <m.Sub as |s|>
                    <s.Trigger>مشاركة</s.Trigger>
                    <s.Content><m.Item>الرسائل</m.Item></s.Content>
                  </m.Sub>
                </m.Content>
              </bar.Menu>
            </Menubar>
          </DirectionProvider>
        </div>
      </template>,
    )
    const menubar = new MenubarPartsHarness()
    const file = menubar.menu('ملف')
    const content = file.content!
    finishAnimations(content)
    // its start is the right edge, 4px past the trigger’s
    await the(Math.abs(rect(content).right - (rect(file.trigger).right + 4)) <= 1).should.be.true()
    // ps-7
    await the(getComputedStyle(file.item('إعادة تحميل')).paddingRight).should.equal('28px')
    const checkbox = file.item('عناوين URL الكاملة')
    const indicator = menubar.checkIndicatorOf(checkbox)!
    // the check on the right
    await the(Math.abs(rect(indicator).right - (rect(checkbox).right - 6)) <= 1).should.be.true()
    const chevron = menubar.chevronOf(file.item('مشاركة'))!
    // the chevron points left
    await the(getComputedStyle(chevron).rotate).should.equal('180deg')
    await a11yAudit()
  })

  test('the trigger and item modifiers style your own elements', async function () {
    await render(
      <template>
        <Menubar as |bar|>
          <bar.Menu as |m|>
            <button type="button" {{m.trigger}}>Mine</button>
            <m.Content>
              <a href="#somewhere" {{m.item inset=true}}>A link</a>
            </m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarPartsHarness()
    const mine = menubar.menu('Mine')
    await menubar.classesOf(mine.trigger).should.include('jn-menubar-trigger')
    await menubar.attributeOf(mine.trigger, 'data-slot').should.equal('menubar-trigger')
    await mine.open()
    await menubar.classesOf(mine.item('A link')).should.include('jn-menubar-item')
    await menubar.attributeOf(mine.item('A link'), 'data-slot').should.equal('menubar-item')
    await menubar.attributeOf(mine.item('A link'), 'data-inset').should.equal('true')
    await a11yAudit()
  })

  test('@as renders a part as another element, styled the same', async function () {
    await render(
      <template>
        <Menubar @as="span" as |bar|>
          <bar.Menu as |m|>
            <m.Trigger @as="span">File</m.Trigger>
            <m.Content>
              <m.Group @as="section">
                <m.Label @as="span">Tabs</m.Label>
                <m.Item @as="span">New Tab</m.Item>
              </m.Group>
              <m.Separator @as="span" />
              <m.CheckboxItem @as="span" @checked={{true}}>Bookmarks Bar</m.CheckboxItem>
            </m.Content>
          </bar.Menu>
        </Menubar>
      </template>,
    )
    const menubar = new MenubarPartsHarness()
    await menubar.tagNameOf('element').should.equal('span')
    await menubar.classesOf('element').should.include('jn-menubar')
    await menubar.attributeOf('element', 'role').should.equal('menubar')
    // h-8
    await the(getComputedStyle(menubar.element).height).should.equal('32px')
    const file = menubar.menu('File')
    await menubar.tagNameOf(file.trigger).should.equal('span')
    await menubar.classesOf(file.trigger).should.include('jn-menubar-trigger')
    await menubar.attributeOf(file.trigger, 'data-slot').should.equal('menubar-trigger')
    await menubar.attributeOf(file.trigger, 'role').should.equal('menuitem')
    // px-1.5
    await the(getComputedStyle(file.trigger).paddingInlineStart).should.equal('6px')
    await a11yAudit()

    await file.open()
    const content = file.content!
    await menubar.tagNameOf(menubar.slot(content, 'menubar-group')).should.equal('section')
    const label = menubar.slot(content, 'menubar-label')
    await menubar.tagNameOf(label).should.equal('span')
    await menubar.textOf(label).should.equal('Tabs')
    await menubar.tagNameOf(file.item('New Tab')).should.equal('span')
    await menubar.classesOf(file.item('New Tab')).should.include('jn-menubar-item')
    await menubar.attributeOf(file.item('New Tab'), 'data-slot').should.equal('menubar-item')
    await menubar.attributeOf(file.item('New Tab'), 'role').should.equal('menuitem')
    const separator = menubar.slot(content, 'menubar-separator')
    await menubar.tagNameOf(separator).should.equal('span')
    await menubar.attributeOf(separator, 'role').should.equal('separator')
    await menubar.tagNameOf(file.item('Bookmarks Bar')).should.equal('span')
    await menubar
      .attributeOf(file.item('Bookmarks Bar'), 'data-slot')
      .should.equal('menubar-checkbox-item')
    await menubar.attributeOf(file.item('Bookmarks Bar'), 'aria-checked').should.equal('true')
    await a11yAudit()
  })
})
