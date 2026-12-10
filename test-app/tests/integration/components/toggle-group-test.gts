import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Bold, Italic } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Icon,
  ToggleGroup,
  toggleGroupItemAttributes,
  toggleGroupItemClasses,
} from '@ember-joinery/ember'
import { ToggleGroupHarness, tab, the } from '@ember-joinery/test-support'

const px = (value: string) => Number.parseFloat(value)

/** A colour, resolved by the browser, to compare two. */
function colour(value: string): string {
  const probe = document.createElement('span')
  probe.style.backgroundColor = value
  document.body.append(probe)
  const resolved = getComputedStyle(probe).backgroundColor
  probe.remove()
  return resolved
}

module('Integration | components | toggle-group', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on the group and its items', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" @variant="outline" @name="format" aria-label="Format" as |g|>
          <g.Item @value="bold" aria-label="Toggle bold"><Icon @icon={{Bold}} /></g.Item>
          <g.Item @value="italic" aria-label="Toggle italic"><Icon @icon={{Italic}} /></g.Item>
        </ToggleGroup>
        <ToggleGroup @type="single" @name="plain" aria-label="Plain" as |g|>
          <g.Item @value="a" @variant="outline" @size="sm">A</g.Item>
        </ToggleGroup>
      </template>,
    )
    const format = new ToggleGroupHarness('format')
    await format.classesOf('element').should.include('jn-toggle-group')
    await format.classesOf('element').should.include('group/toggle-group')
    await format.attributeOf('element', 'role').should.equal('group')
    await format.attributeOf('element', 'data-slot').should.equal('toggle-group')
    await format.attributeOf('element', 'data-variant').should.equal('outline')
    // only the arguments given, as upstream
    await format.attributeOf('element', 'data-size').should.be.null()
    await format.attributeOf('element', 'data-spacing').should.equal('2')
    await format.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await format.read('variant').should.equal('outline')
    await format.read('spacing').should.equal(2)
    for (const item of format.items) {
      await format.classesOf(item).should.include('jn-toggle-group-item')
      await format.classesOf(item).should.include('jn-toggle')
      await format.classesOf(item).should.include('group/toggle')
      // the group's variant
      await format.classesOf(item).should.include('jn-toggle-variant-outline')
      await format.classesOf(item).should.include('jn-toggle-size-default')
      await format.attributeOf(item, 'data-slot').should.equal('toggle-group-item')
      await format.attributeOf(item, 'data-variant').should.equal('outline')
      await format.attributeOf(item, 'data-size').should.equal('default')
      await format.attributeOf(item, 'data-spacing').should.equal('2')
      await format.attributeOf(item, 'type').should.equal('button')
    }
    await format.read('label', 'bold').should.equal('Toggle bold')

    const plain = new ToggleGroupHarness('plain')
    await plain.attributeOf('element', 'data-variant').should.be.null()
    // without the group's, the item's own
    await plain.attributeOf(plain.item('a'), 'data-variant').should.equal('outline')
    await plain.attributeOf(plain.item('a'), 'data-size').should.equal('sm')
    await a11yAudit()
  })

  test('its style sheet lays it out and sizes its items, without Tailwind', async function () {
    await render(
      <template>
        <ToggleGroup @type="single" @variant="outline" @name="spaced" aria-label="Spaced" as |g|>
          <g.Item @value="top">Top</g.Item>
          <g.Item @value="bottom">Bottom</g.Item>
        </ToggleGroup>
        <ToggleGroup
          @type="single"
          @size="sm"
          @spacing={{1}}
          @name="small"
          aria-label="Small"
          as |g|
        >
          <g.Item @value="top">Top</g.Item>
        </ToggleGroup>
      </template>,
    )
    const spaced = new ToggleGroupHarness('spaced')
    await spaced.styleOf('element', 'display').should.equal('flex')
    await spaced.styleOf('element', 'flex-direction').should.equal('row')
    // gap-[--spacing(var(--gap))], with @spacing 2
    await spaced.styleOf('element', 'column-gap').should.equal('8px')
    // rounded-lg
    await spaced.styleOf('element', 'border-top-left-radius').should.equal('10px')
    const item = spaced.item('top')
    // a toggle: h-8
    await spaced.styleOf(item, 'height').should.equal('32px')
    // outline
    await spaced.styleOf(item, 'border-top-width').should.equal('1px')
    // each item its own corners
    await spaced.styleOf(item, 'border-top-left-radius').should.equal('10px')
    await spaced.styleOf(item, 'flex-shrink').should.equal('0')

    const small = new ToggleGroupHarness('small')
    // @spacing 1
    await small.styleOf('element', 'column-gap').should.equal('4px')
    // data-[size=sm]:rounded-[min(var(--radius-md),10px)]
    await small.styleOf('element', 'border-top-left-radius').should.equal('8px')
    // the group size: h-7
    await small.styleOf(small.item('top'), 'height').should.equal('28px')
    await a11yAudit()
  })

  test('@spacing={{0}} joins the items: inner corners square, one border between', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" @variant="outline" @spacing={{0}} aria-label="Joined" as |g|>
          <g.Item @value="a">A</g.Item>
          <g.Item @value="b">B</g.Item>
          <g.Item @value="c">C</g.Item>
        </ToggleGroup>
      </template>,
    )
    const group = new ToggleGroupHarness()
    await group.styleOf('element', 'column-gap').should.equal('0px')
    const [first, middle, last] = group.items
    // the first keeps its start corners
    await group.styleOf(first!, 'border-top-left-radius').should.equal('10px')
    await group.styleOf(first!, 'border-top-right-radius').should.equal('0px')
    // rounded-none
    await group.styleOf(middle!, 'border-top-left-radius').should.equal('0px')
    // border-s-0: no double border
    await group.styleOf(middle!, 'border-left-width').should.equal('0px')
    // px-2
    await group.styleOf(middle!, 'padding-left').should.equal('8px')
    // the first keeps its start border
    await group.styleOf(first!, 'border-left-width').should.equal('1px')
    // the last keeps its end corners
    await group.styleOf(last!, 'border-top-right-radius').should.equal('10px')
    await a11yAudit()
  })

  test('vertical: the items stack and stretch, and up and down move focus', async function () {
    await render(
      <template>
        <ToggleGroup
          @type="multiple"
          @orientation="vertical"
          @spacing={{1}}
          @defaultValue={{array "bold" "italic"}}
          aria-label="Format"
          as |g|
        >
          <g.Item @value="bold" aria-label="Toggle bold"><Icon @icon={{Bold}} /></g.Item>
          <g.Item @value="italic" aria-label="Toggle italic"><Icon @icon={{Italic}} /></g.Item>
        </ToggleGroup>
      </template>,
    )
    const group = new ToggleGroupHarness()
    await group.read('orientation').should.equal('vertical')
    // data-vertical:flex-col
    await group.styleOf('element', 'flex-direction').should.equal('column')
    // data-vertical:items-stretch
    await group.styleOf('element', 'align-items').should.equal('stretch')
    await group.styleOf('element', 'row-gap').should.equal('4px')
    await group.read('value').should.eql(['bold', 'italic'])
    await tab()
    await group.read('focused').should.equal('bold')
    await group.press('ArrowDown')
    await group.read('focused').should.equal('italic')
    await group.press('ArrowRight')
    // a vertical group ignores left and right
    await group.read('focused').should.equal('italic')
    await a11yAudit()
  })

  test('pressing items, single and multiple, and the pressed background', async function () {
    await render(
      <template>
        {{! The background eases in (transition-all); read where it ends. }}
        <style>
          [data-slot="toggle-group-item"] {
            transition: none !important;
          }
        </style>
        <ToggleGroup @type="single" @defaultValue="all" @name="single" aria-label="Show" as |g|>
          <g.Item @value="all">All</g.Item>
          <g.Item @value="missed">Missed</g.Item>
        </ToggleGroup>
        <ToggleGroup @type="multiple" @name="multiple" aria-label="Format" as |g|>
          <g.Item @value="bold">Bold</g.Item>
          <g.Item @value="italic">Italic</g.Item>
        </ToggleGroup>
      </template>,
    )
    const single = new ToggleGroupHarness('single')
    await single.read('type').should.equal('single')
    // data-[state=on]:bg-muted
    await single
      .styleOf(single.item('all'), 'background-color')
      .should.equal(colour('var(--muted)'))
    await single.toggle('missed')
    await single.read('value').should.eql(['missed'])

    const multiple = new ToggleGroupHarness('multiple')
    await multiple.toggle('bold')
    await multiple.toggle('italic')
    await multiple.read('value').should.eql(['bold', 'italic'])
    await a11yAudit()
  })

  test('disabled: every item dimmed and out of reach', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" @disabled={{true}} aria-label="Format" as |g|>
          <g.Item @value="bold">Bold</g.Item>
        </ToggleGroup>
      </template>,
    )
    const group = new ToggleGroupHarness()
    await group.read('isDisabled').should.be.true()
    await group.styleOf(group.item('bold'), 'opacity').should.equal('0.5')
    await group.toggle('bold').catch(() => undefined)
    await group.read('value').should.eql([])
    await a11yAudit()
  })

  test('g.item renders the same as g.Item, on an element of your own', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" @variant="outline" @size="lg" aria-label="Format" as |g|>
          <g.Item @value="bold" data-case="component">Bold</g.Item>
          <button type="button" data-case="modifier" {{g.item value="italic"}}>Italic</button>
        </ToggleGroup>
      </template>,
    )
    const group = new ToggleGroupHarness()
    const component = rendering(group.item('bold'))
    const modified = rendering(group.item('italic'))
    modified.attributes['data-test-jn-value'] = 'bold'
    await the(modified).should.eql(component)
    await the(component.classes).should.eql(
      toggleGroupItemClasses({ variant: 'outline', size: 'lg' }).split(' ').sort(),
    )
    await the(
      toggleGroupItemAttributes({ variant: 'outline', size: 'lg', spacing: 2 })['data-size'],
    ).should.equal('lg')
    await group.toggle('italic')
    await group.read('value').should.eql(['italic'])
    await a11yAudit()
  })

  test('RTL: joined items square off the corners on their own sides', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ToggleGroup @type="single" @variant="outline" @spacing={{0}} aria-label="عرض" as |g|>
            <g.Item @value="list">قائمة</g.Item>
            <g.Item @value="grid">شبكة</g.Item>
          </ToggleGroup>
        </DirectionProvider>
      </template>,
    )
    const group = new ToggleGroupHarness()
    const [first, second] = group.items
    // the first is on the right
    await group.styleOf(first!, 'border-top-right-radius').should.equal('10px')
    await group.styleOf(first!, 'border-top-left-radius').should.equal('0px')
    // the second has no start border
    await the(px(await group.styleOf(second!, 'border-right-width'))).should.equal(0)
    await group.styleOf(second!, 'border-top-left-radius').should.equal('10px')
    const a = await group.boxOf(first!)
    const b = await group.boxOf(second!)
    // the items run right to left
    await the(a.left > b.left).should.be.true()
    await group.focus('list')
    await group.press('ArrowLeft')
    // the left arrow moves forward
    await group.read('focused').should.equal('grid')
    await a11yAudit()
  })
})
