import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ContextMenu } from '@ember-joinery/ember'
import { ContextMenuHarness, pressKey, the } from '@ember-joinery/test-support'
import { StyledContextMenuHarness } from 'test-app/tests/helpers/harnesses/components/context-menu'

const px = (value: string) => Number.parseFloat(value)

function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.body.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

function finishAnimations(element: Element) {
  for (const animation of element.getAnimations({ subtree: true })) animation.finish()
}

const Area = <template>
  <style>
    .cm-area {
      position: fixed;
      top: 100px;
      left: 100px;
      display: flex;
      width: 300px;
      height: 150px;
    }
  </style>
</template>

class People {
  @tracked value = 'sam'
  set = (value: string) => (this.value = value)
}

module('Integration | components | context-menu', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream’s classes and slots', async function () {
    await render(
      <template>
        <Area />
        <ContextMenu @name="page" as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content>
            <c.Group>
              <c.Label>People</c.Label>
              <c.Item>Back <c.Shortcut>⌘[</c.Shortcut></c.Item>
            </c.Group>
            <c.Separator />
            <c.CheckboxItem @checked={{true}}>Show Bookmarks</c.CheckboxItem>
            <c.RadioGroup @value="pedro" as |g|>
              <g.Item @value="pedro">Pedro Duarte</g.Item>
            </c.RadioGroup>
            <c.Sub as |s|>
              <s.Trigger>More Tools</s.Trigger>
              <s.Content><c.Item @variant="destructive">Delete</c.Item></s.Content>
            </c.Sub>
          </c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new StyledContextMenuHarness('page')
    await menu.classesOf('trigger').should.include('jn-context-menu-trigger')
    await menu.attributeOf('trigger', 'data-slot').should.equal('context-menu-trigger')
    // select-none
    await menu.styleOf('trigger', 'user-select').should.equal('none')

    await menu.open({ x: 150, y: 150 })
    await menu.classesOf('content').should.include('jn-context-menu-content')
    await menu.classesOf('content').should.include('jn-menu-target')
    await menu.classesOf('content').should.not.include('jn-menu-translucent')
    await menu.attributeOf('content', 'data-slot').should.equal('context-menu-content')
    await menu.locate(menu.slot('context-menu-group')).should.not.be.absent()
    await menu.classesOf(menu.slot('context-menu-label')).should.include('jn-context-menu-label')
    const back = menu.item('Back')
    await menu.classesOf(back).should.include('jn-context-menu-item')
    await menu.classesOf(back).should.include('group/context-menu-item')
    await menu.attributeOf(back, 'data-variant').should.equal('default')
    await menu.textOf(menu.slot('context-menu-shortcut', back)).should.equal('⌘[')
    await menu.locate(menu.slot('context-menu-separator')).should.not.be.absent()
    await menu
      .classesOf(menu.item('Show Bookmarks'))
      .should.include('jn-context-menu-checkbox-item')
    // upstream’s context menu gives the span none
    await menu.attributeOf(menu.indicator('Show Bookmarks'), 'data-slot').should.be.null()
    await menu.classesOf(menu.item('Pedro Duarte')).should.include('jn-context-menu-radio-item')
    await menu.locate(menu.slot('context-menu-radio-group')).should.not.be.absent()
    await menu.classesOf(menu.item('More Tools')).should.include('jn-context-menu-sub-trigger')
    await a11yAudit()

    const sub = menu.sub('More Tools')
    await sub.open()
    await menu.classesOf(sub.content).should.include('jn-context-menu-sub-content')
    await menu.attributeOf(sub.content, 'data-slot').should.equal('context-menu-sub-content')
    await the(sub.variant('Delete')).should.equal('destructive')
    await a11yAudit()
  })

  test('its modifiers render what its parts do: the trigger, a sub trigger and a radio item', async function () {
    const people = new People()
    await render(
      <template>
        <Area />
        <ContextMenu @name="parts" as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
        </ContextMenu>
        <ContextMenu @name="modifiers" as |c|>
          <div class="cm-area" data-case="modifier" {{c.trigger}}>Right click here</div>
          <c.Content>
            <c.Sub as |s|>
              <s.Trigger @inset={{true}}>More Tools</s.Trigger>
              <s.Content><c.Item>Save Page...</c.Item></s.Content>
            </c.Sub>
            <c.Sub as |s|>
              <div data-case="modifier" {{s.trigger inset=true}}>Navigate</div>
              <s.Content><c.Item>Back</c.Item></s.Content>
            </c.Sub>
            <c.RadioGroup @value={{people.value}} @onValueChange={{people.set}} as |g|>
              <g.Item @value="pedro" @inset={{true}}>Pedro Duarte</g.Item>
              <div data-case="modifier" {{g.item value="colm" inset=true}}>Colm Tuite</div>
            </c.RadioGroup>
          </c.Content>
        </ContextMenu>
      </template>,
    )
    const parts = new ContextMenuHarness('parts')
    const menu = new ContextMenuHarness('modifiers')
    // the trigger
    await the(rendering(menu.trigger)).should.eql(rendering(parts.trigger))
    // select-none
    await menu.styleOf('trigger', 'user-select').should.equal('none')

    await menu.open({ x: 150, y: 150 })
    // Each sub trigger has an id, and names its own content, of its own.
    const subTrigger = (label: string) => {
      const { classes, attributes } = rendering(menu.item(label))
      delete attributes['id']
      delete attributes['aria-controls']
      return { classes, attributes }
    }
    // a sub trigger
    await the(subTrigger('Navigate')).should.eql(subTrigger('More Tools'))
    // styled as one
    await menu.styleOf(menu.item('Navigate'), 'display').should.equal('flex')
    await menu.read('role', 'Colm Tuite').should.equal('menuitemradio')
    const radio = rendering(menu.item('Colm Tuite'))
    radio.attributes['data-test-jn-value'] = 'pedro'
    // a radio item
    await the(radio).should.eql(rendering(menu.item('Pedro Duarte')))
    await a11yAudit()

    await menu.select('Colm Tuite')
    // it selects as the Item does
    await the(people.value).should.equal('colm')
    await a11yAudit()
  })

  test('its style sheet sizes and places it at the pointer, without Tailwind', async function () {
    await render(
      <template>
        <Area />
        <ContextMenu as |c|>
          <c.Trigger class="cm-area">Right click here</c.Trigger>
          <c.Content>
            <c.Item>Back</c.Item>
            <c.Sub as |s|>
              <s.Trigger>More Tools</s.Trigger>
              <s.Content><c.Item>Save Page...</c.Item></s.Content>
            </c.Sub>
          </c.Content>
        </ContextMenu>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await menu.open({ x: 150, y: 120 })
    await menu.sub('More Tools').open()
    finishAnimations(menu.content!)
    // min-w-36
    await menu.styleOf('content', 'min-width').should.equal('144px')
    // p-1
    await menu.styleOf('content', 'padding-top').should.equal('4px')
    await menu.styleOf('content', 'background-color').should.equal(token('--popover'))
    const box = await menu.boxOf('content')
    // to the pointer’s right, 2px off
    await the(Math.abs(box.left - 152)).should.not.be.above(1)
    // level with it
    await the(Math.abs(box.top - 120)).should.not.be.above(1)
    const back = menu.item('Back')
    await the(px(await menu.styleOf(back, 'font-size'))).should.equal(14)
    await menu.styleOf(back, 'padding-inline-start').should.equal('6px')
    const subContent = menu.sub('More Tools').content!
    finishAnimations(subContent)
    // min-w-32
    await menu.styleOf(subContent, 'min-width').should.equal('128px')
    // a border, where the dropdown menu’s has a ring
    await menu.styleOf(subContent, 'border-top-width').should.equal('1px')
    await a11yAudit()
  })

  test('the keyboard, and right to left', async function () {
    await render(
      <template>
        <Area />
        <DirectionProvider @dir="rtl">
          <ContextMenu as |c|>
            <c.Trigger class="cm-area">انقر هنا</c.Trigger>
            <c.Content>
              <c.Sub as |s|>
                <s.Trigger>التنقل</s.Trigger>
                <s.Content><c.Item>رجوع</c.Item></s.Content>
              </c.Sub>
              <c.Item>إعادة تحميل</c.Item>
            </c.Content>
          </ContextMenu>
        </DirectionProvider>
      </template>,
    )
    const menu = new ContextMenuHarness()
    await menu.open()
    // Placed by Floating UI (its anchor is the pointer): there at once, not sliding into place,
    // so the submenu below measures it where it stays.
    const content = menu.content!
    // no slide into place
    await menu.styleOf('content', 'left').should.equal(content.style.left)
    await menu.styleOf('content', 'top').should.equal(content.style.top)
    await pressKey('ArrowDown')
    await menu.read('highlighted').should.equal('التنقل')
    await pressKey('ArrowLeft')
    const sub = menu.sub('التنقل')
    // ArrowLeft opens a submenu right to left
    await the(sub.isOpen).should.be.true()
    await the(sub.highlighted).should.equal('رجوع')
    await the(sub.side).should.equal('left')
    await pressKey('ArrowRight')
    await the(sub.isOpen).should.be.false()
    await menu.pressEscape()
    await menu.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
