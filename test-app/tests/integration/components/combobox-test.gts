import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { array, get } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Combobox } from '@ember-joinery/ember'
import { ComboboxHarness, hover, pressKey, the } from '@ember-joinery/test-support'
import { Combo } from 'test-app/tests/helpers/harnesses/components/combobox'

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

const frameworks = ['Next.js', 'SvelteKit', 'Nuxt.js', 'Remix', 'Astro']

module('Integration | components | combobox', function (hooks) {
  setupRenderingTest(hooks)

  test('the input renders upstream’s input group, with its chevron button', async function () {
    await render(
      <template>
        <Combobox @name="framework" @items={{frameworks}} as |c|>
          <c.Input placeholder="Select a framework" />
          <c.Content>
            <c.Empty>No items found.</c.Empty>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new Combo('framework')
    const group = combobox.part('input-group')
    await combobox.classesOf(group).should.include('jn-input-group')
    await combobox.classesOf(group).should.include('jn-combobox-input')
    await combobox.attributeOf(group, 'data-slot').should.equal('input-group')
    await combobox.attributeOf(group, 'role').should.equal('group')
    await combobox.classesOf('input').should.include('jn-input')
    await combobox.classesOf('input').should.include('jn-input-group-input')
    await combobox.attributeOf('input', 'data-slot').should.equal('input-group-control')
    await combobox.attributeOf('input', 'placeholder').should.equal('Select a framework')
    await combobox.classesOf('trigger').should.include('jn-input-group-button')
    await combobox.classesOf('trigger').should.include('jn-combobox-trigger')
    await combobox.classesOf('trigger').should.include('jn-button-variant-ghost')
    await combobox.attributeOf('trigger', 'data-slot').should.equal('input-group-button')
    await combobox.attributeOf('trigger', 'data-size').should.equal('icon-xs')
    // named, though upstream’s isn’t
    await combobox.attributeOf('trigger', 'aria-label').should.equal('Show options')
    await combobox.attributeOf('trigger', 'tabindex').should.equal('-1')
    await combobox.classesOf('triggerIcon').should.include('jn-combobox-trigger-icon')
    // no clear button without @showClear
    await combobox.read('clearButton').should.be.null()

    // h-8
    await combobox.styleOf(group, 'height').should.equal('32px')
    await combobox.styleOf(group, 'display').should.equal('flex')
    await combobox.styleOf(group, 'border-top-width').should.equal('1px')
    await combobox.styleOf(group, 'border-top-color').should.equal(token('--input'))
    // rounded-lg
    await combobox.styleOf(group, 'border-top-left-radius').should.equal('10px')
    // size-6
    await combobox.styleOf('trigger', 'width').should.equal('24px')
    // the input has no border of its own
    await combobox.styleOf('input', 'border-top-width').should.equal('0px')
    await a11yAudit()
  })

  test('@groupClass goes on the group, where upstream’s className does; class on the input', async function () {
    await render(
      <template>
        <style>
          .wide-group {
            width: 300px;
          }
          .own-input {
            letter-spacing: 2px;
          }
        </style>
        <Combobox @name="framework" @items={{frameworks}} as |c|>
          <c.Input @groupClass="wide-group" class="own-input" placeholder="Select a framework" />
          <c.Content>
            <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness('framework')
    const group = combobox.part('input-group')
    await combobox.classesOf(group).should.include('wide-group')
    await combobox.classesOf(group).should.include('jn-combobox-input')
    await combobox.classesOf('input').should.include('own-input')
    await combobox.classesOf('input').should.include('jn-input')
    await combobox.classesOf('input').should.not.include('wide-group')
    // it beats the group’s w-auto
    await combobox.styleOf(group, 'width').should.equal('300px')
    await combobox.styleOf('input', 'letter-spacing').should.equal('2px')
    await a11yAudit()
  })

  test('the group keeps upstream’s w-auto over input-group.css’s w-full', async function () {
    await render(
      <template>
        <div style="display: flex; width: 600px">
          <Combobox @name="framework" @items={{frameworks}} as |c|>
            <c.Input placeholder="Select a framework" />
            <c.Content>
              <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
            </c.Content>
          </Combobox>
        </div>
      </template>,
    )
    const group = new ComboboxHarness('framework').part('input-group')
    const width = group.offsetWidth
    // as wide as its input and buttons, not its container
    await the(width).should.be.below(400)
    await a11yAudit()
  })

  test('the popup and its items are styled, below the input, as wide as the group', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 300px; width: 240px">
          <Combobox @items={{frameworks}} @defaultValue="Remix" as |c|>
            <c.Input placeholder="Select a framework" />
            <c.Content>
              <c.Empty>No items found.</c.Empty>
              <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
            </c.Content>
          </Combobox>
        </div>
      </template>,
    )
    const combobox = new Combo()
    await combobox.open()
    const content = combobox.content!
    finishAnimations(content)
    await combobox.classesOf(content).should.include('jn-combobox-content')
    await combobox.attributeOf(content, 'data-slot').should.equal('combobox-content')
    await combobox.attributeOf(content, 'data-chips').should.equal('false')
    await combobox.attributeOf(content, 'data-side').should.equal('bottom')
    await combobox.attributeOf(content, 'data-align').should.equal('start')
    await combobox.classesOf(content).should.not.include('jn-menu-translucent')
    // bg-popover
    await combobox.styleOf(content, 'background-color').should.equal(token('--popover'))
    // rounded-lg
    await combobox.styleOf(content, 'border-top-left-radius').should.equal('10px')
    // max-h-(--available-height), which beats the sheet’s max-h-72 as upstream’s cn() does
    await combobox
      .styleOf(content, 'max-height')
      .should.equal(await combobox.styleOf(content, '--jn-anchor-available-height'))

    const input = await combobox.boxOf('input')
    const group = await combobox.boxOf(combobox.part('input-group'))
    const popup = await combobox.boxOf(content)
    // at the input’s start
    await the(Math.abs(popup.left - input.left)).should.not.be.above(1)
    // below the group
    await the(popup.top).should.be.above(group.bottom)
    // as wide as the group
    await the(popup.width).should.not.be.below(group.width - 2)

    await combobox.classesOf('list').should.include('jn-combobox-list')
    await combobox.attributeOf('list', 'data-slot').should.equal('combobox-list')
    const item = combobox.item('Astro')
    await combobox.classesOf(item).should.include('jn-combobox-item')
    await combobox.attributeOf(item, 'data-slot').should.equal('combobox-item')
    // py-1
    await combobox.styleOf(item, 'padding-top').should.equal('4px')
    // ps-1.5
    await combobox.styleOf(item, 'padding-inline-start').should.equal('6px')
    // pe-8
    await combobox.styleOf(item, 'padding-inline-end').should.equal('32px')
    // text-sm
    await the(px(await combobox.styleOf(item, 'font-size'))).should.equal(14)
    // the highlighted item: data-highlighted:bg-accent
    await combobox
      .styleOf(combobox.item('Remix'), 'background-color')
      .should.equal(token('--accent'))
    const indicator = combobox.indicatorOf('Remix')
    await combobox.styleOf(indicator, 'position').should.equal('absolute')
    // a check on the chosen item
    await combobox.locate(combobox.checkOf('Remix')).should.not.be.absent()
    await combobox.locate(combobox.indicatorOf('Astro')).should.be.absent()
    const empty = combobox.part('empty')
    await combobox.classesOf(empty).should.include('jn-combobox-empty')
    // hidden while there are items
    await combobox.styleOf(empty, 'display').should.equal('none')

    await combobox.deleteBackward(5)
    await combobox.type('zz')
    await combobox.read('isEmpty').should.be.true()
    // group-data-empty:flex
    await combobox.styleOf(empty, 'display').should.equal('flex')
    await combobox.read('emptyText').should.equal('No items found.')
    await a11yAudit()
  })

  test('@showClear: the clear button takes the chevron’s place while there is a value', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @defaultValue="Next.js" as |c|>
          <c.Input placeholder="Select a framework" @showClear={{true}} />
          <c.Content><c.List as |item|><c.Item
                @value={{item}}
              >{{item}}</c.Item></c.List></c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new ComboboxHarness()
    await combobox.classesOf('clearButton').should.include('jn-combobox-clear')
    await combobox.attributeOf('clearButton', 'data-slot').should.equal('combobox-clear')
    await combobox.attributeOf('clearButton', 'aria-label').should.equal('Clear')
    // the chevron hides
    await combobox.styleOf('trigger', 'display').should.equal('none')
    await combobox.clear()
    await combobox.read('inputValue').should.equal('')
    await combobox.read('clearButton').should.be.null()
    // and comes back
    await combobox.styleOf('trigger', 'display').should.not.equal('none')
    await a11yAudit()
  })

  test('@disabled and aria-invalid', async function () {
    await render(
      <template>
        <Combobox @items={{frameworks}} @name="off" as |c|>
          <c.Input placeholder="Select a framework" @disabled={{true}} />
          <c.Content><c.List as |item|><c.Item
                @value={{item}}
              >{{item}}</c.Item></c.List></c.Content>
        </Combobox>
        <Combobox @items={{frameworks}} @name="bad" as |c|>
          <c.Input placeholder="Select a framework" aria-invalid="true" />
          <c.Content><c.List as |item|><c.Item
                @value={{item}}
              >{{item}}</c.Item></c.List></c.Content>
        </Combobox>
      </template>,
    )
    const off = new ComboboxHarness('off')
    await the(off.input!.disabled).should.be.true()
    await the((off.trigger as HTMLButtonElement).disabled).should.be.true()
    // has-disabled:opacity-50
    await off.styleOf(off.part('input-group'), 'opacity').should.equal('0.5')
    const bad = new ComboboxHarness('bad')
    await bad.read('isInvalid').should.be.true()
    // the group draws the destructive border
    await bad
      .styleOf(bad.part('input-group'), 'border-top-color')
      .should.equal(token('--destructive'))
    await a11yAudit()
  })

  test('chips: a field of chips, each with its remove button, and the list as wide as the field', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 100px; left: 300px; width: 320px">
          <Combobox
            @items={{frameworks}}
            @multiple={{true}}
            @defaultValue={{array "Next.js"}}
            as |c|
          >
            <c.Chips>
              <c.Value as |values|>
                {{#each values as |value|}}<c.Chip @value={{value}}>{{value}}</c.Chip>{{/each}}
                <c.ChipsInput aria-label="Frameworks" />
              </c.Value>
            </c.Chips>
            <c.Content @anchor={{c.chipsElement}}>
              <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
            </c.Content>
          </Combobox>
        </div>
      </template>,
    )
    const combobox = new Combo()
    const chips = combobox.part('chips')
    await combobox.classesOf(chips).should.include('jn-combobox-chips')
    await combobox.attributeOf(chips, 'data-slot').should.equal('combobox-chips')
    const chip = combobox.chip('Next.js')
    await combobox.classesOf(chip).should.include('jn-combobox-chip')
    await combobox.attributeOf(chip, 'data-slot').should.equal('combobox-chip')
    const remove = combobox.chipRemove('Next.js')
    await combobox.classesOf(remove).should.include('jn-combobox-chip-remove')
    await combobox.classesOf(remove).should.include('jn-button-size-icon-xs')
    await combobox.attributeOf(remove, 'aria-label').should.equal('Remove')
    await combobox.classesOf('input').should.include('jn-combobox-chip-input')
    await combobox.attributeOf('input', 'data-slot').should.equal('combobox-chip-input')
    await combobox.styleOf(chips, 'display').should.equal('flex')
    // min-h-8
    await combobox.styleOf(chips, 'min-height').should.equal('32px')
    // bg-muted
    await combobox.styleOf(chip, 'background-color').should.equal(token('--muted'))
    // h-[calc(--spacing(5.25))]
    await combobox.styleOf(chip, 'height').should.equal('21px')

    await combobox.open()
    const content = combobox.content!
    finishAnimations(content)
    await combobox.attributeOf(content, 'data-chips').should.equal('true')
    const contentBox = await combobox.boxOf(content)
    const chipsBox = await combobox.boxOf(chips)
    // as wide as the chips
    await the(Math.abs(contentBox.width - chipsBox.width)).should.not.be.above(1)
    await combobox.pressItem('Astro')
    await combobox.read('chips').should.eql(['Next.js', 'Astro'])
    await combobox.removeChip('Next.js')
    await combobox.read('chips').should.eql(['Astro'])
    await a11yAudit()
  })

  test('the input in the popup, behind a Button of your own', async function () {
    const countries = [
      { code: '', label: 'Select country' },
      { code: 'ar', label: 'Argentina' },
      { code: 'br', label: 'Brazil' },
    ]
    await render(
      <template>
        <Combobox @items={{countries}} @defaultValue={{get countries 0}} as |c|>
          <Button @variant="outline" aria-label="Country" {{c.trigger}}>
            <c.Value />
            <c.TriggerIcon />
          </Button>
          <c.Content>
            <c.Input @showTrigger={{false}} placeholder="Search" />
            <c.List as |item|><c.Item @value={{item}}>{{get item "label"}}</c.Item></c.List>
          </c.Content>
        </Combobox>
      </template>,
    )
    const combobox = new Combo()
    await combobox.textOf('trigger').should.equal('Select country')
    await combobox.attributeOf('trigger', 'data-slot').should.equal('button')
    await combobox.pressTrigger()
    finishAnimations(combobox.content!)
    await combobox.isFocusedAt('input').should.be.true()
    const group = combobox.part('input-group')
    // m-1, in the popup
    await combobox.styleOf(group, 'margin-top').should.equal('4px')
    // mb-0
    await combobox.styleOf(group, 'margin-bottom').should.equal('0px')
    // no chevron inside
    await combobox.locate('groupButton').should.be.absent()
    await combobox.type('arg')
    await pressKey('ArrowDown')
    await pressKey('Enter')
    await combobox.textOf('trigger').should.equal('Argentina')
    await a11yAudit()
  })

  test('right to left: the check mark and the chips flip', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Combobox @items={{frameworks}} @defaultValue="Remix" as |c|>
            <c.Input placeholder="اختر" />
            <c.Content><c.List as |item|><c.Item
                  @value={{item}}
                >{{item}}</c.Item></c.List></c.Content>
          </Combobox>
        </DirectionProvider>
      </template>,
    )
    const combobox = new Combo()
    const group = await combobox.boxOf(combobox.part('input-group'))
    const trigger = await combobox.boxOf('trigger')
    // the chevron is at the left
    await the(trigger.left).should.be.below(group.left + group.width / 2)
    await combobox.open()
    const item = await combobox.boxOf(combobox.item('Remix'))
    const indicator = await combobox.boxOf(combobox.indicatorOf('Remix'))
    // the check is at the left
    await the(indicator.left).should.be.below(item.left + item.width / 2)
    await hover(combobox.item('Astro'))
    await combobox.read('highlighted').should.equal('Astro')
    await a11yAudit()
  })
})
