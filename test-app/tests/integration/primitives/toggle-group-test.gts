import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ToggleGroup } from '@ember-joinery/primitives/toggle-group'
import { ToggleGroupHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

class Value {
  @tracked value = 'left'
  changes: string[] = []
  set = (value: string) => {
    this.changes.push(value)
    this.value = value
  }
}

module('Integration | primitives | toggle-group', function (hooks) {
  setupRenderingTest(hooks)

  test('multiple: a group of toggles, any number pressed', async function () {
    const changes: string[][] = []
    const change = (value: string[]) => changes.push(value)
    await render(
      <template>
        <ToggleGroup
          @type="multiple"
          @defaultValue={{array "bold"}}
          @onValueChange={{change}}
          @name="format"
          aria-label="Format"
          as |g|
        >
          <g.Item @value="bold" aria-label="Bold">B</g.Item>
          <g.Item @value="italic" as |pressed|>Italic{{if pressed " on"}}</g.Item>
          <g.Item @value="underline" aria-label="Underline">U</g.Item>
          <output data-test-count>{{g.value.length}}</output>
        </ToggleGroup>
      </template>,
    )
    const format = new ToggleGroupHarness('format')
    await format.attributeOf('element', 'role').should.equal('group')
    await format.read('type').should.equal('multiple')
    await format.read('itemValues').should.eql(['bold', 'italic', 'underline'])
    for (const item of format.items) {
      await format.tagNameOf(item).should.equal('button')
      await format.attributeOf(item, 'type').should.equal('button')
      await format.attributeOf(item, 'role').should.be.null()
    }
    await format.attributeOf(format.item('bold'), 'aria-pressed').should.equal('true')
    await format.attributeOf(format.item('bold'), 'data-state').should.equal('on')
    await format.attributeOf(format.item('italic'), 'aria-pressed').should.equal('false')
    await format.attributeOf(format.item('italic'), 'data-state').should.equal('off')
    await format.read('value').should.eql(['bold'])

    await format.toggle('italic')
    await format.read('value').should.eql(['bold', 'italic'])
    // an item yields whether it is pressed
    await format.textOf(format.item('italic')).should.equal('Italic on')
    // the group yields its value
    await new FixtureHarness('count').textOf().should.equal('2')
    await format.toggle('bold')
    await format.read('value').should.eql(['italic'])
    await the(changes).should.eql([['bold', 'italic'], ['italic']])
    await a11yAudit()
  })

  test('single: radios, one pressed at a time, or none', async function () {
    const changes: string[] = []
    const change = (value: string) => changes.push(value)
    await render(
      <template>
        <ToggleGroup
          @type="single"
          @defaultValue="all"
          @onValueChange={{change}}
          aria-label="Show"
          as |g|
        >
          <g.Item @value="all">All</g.Item>
          <g.Item @value="missed">Missed</g.Item>
        </ToggleGroup>
      </template>,
    )
    const show = new ToggleGroupHarness()
    await show.read('type').should.equal('single')
    await show.attributeOf(show.item('all'), 'role').should.equal('radio')
    await show.attributeOf(show.item('all'), 'aria-checked').should.equal('true')
    // a radio has no aria-pressed
    await show.attributeOf(show.item('all'), 'aria-pressed').should.be.null()
    await show.read('value').should.eql(['all'])

    await show.toggle('missed')
    // pressing one lets go of the other
    await show.read('value').should.eql(['missed'])
    await show.attributeOf(show.item('all'), 'aria-checked').should.equal('false')
    await show.toggle('missed')
    // and pressing it again lets it go
    await show.read('value').should.eql([])
    await the(changes).should.eql(['missed', ''])
    await a11yAudit()
  })

  test('controlled: @value is the value, and @onValueChange asks for a new one', async function () {
    const align = new Value()
    const asked: string[] = []
    const ask = (value: string) => asked.push(value)
    await render(
      <template>
        <ToggleGroup
          @type="single"
          @value={{align.value}}
          @onValueChange={{align.set}}
          @name="taken"
          aria-label="Align"
          as |g|
        >
          <g.Item @value="left">Left</g.Item>
          <g.Item @value="right">Right</g.Item>
        </ToggleGroup>
        <ToggleGroup
          @type="single"
          @value="left"
          @onValueChange={{ask}}
          @name="kept"
          aria-label="Kept"
          as |g|
        >
          <g.Item @value="left">Left</g.Item>
          <g.Item @value="right">Right</g.Item>
        </ToggleGroup>
      </template>,
    )
    const taken = new ToggleGroupHarness('taken')
    await taken.toggle('right')
    await taken.read('value').should.eql(['right'])
    align.value = 'left'
    await settled()
    // it follows @value
    await taken.read('value').should.eql(['left'])

    const kept = new ToggleGroupHarness('kept')
    await kept.toggle('right')
    // it asked
    await the(asked).should.eql(['right'])
    // but stays as the caller has it
    await kept.read('value').should.eql(['left'])
    await a11yAudit()
  })

  test('keyboard: one tab stop, the arrows move between items and wrap, Space presses', async function () {
    await render(
      <template>
        <button type="button">Before</button>
        <ToggleGroup @type="multiple" @orientation="horizontal" aria-label="Format" as |g|>
          <g.Item @value="bold">Bold</g.Item>
          <g.Item @value="italic" @disabled={{true}}>Italic</g.Item>
          <g.Item @value="underline">Underline</g.Item>
        </ToggleGroup>
        <button type="button" data-test-after>After</button>
      </template>,
    )
    const format = new ToggleGroupHarness()
    await tab()
    await tab()
    // Tab enters on the first item
    await format.read('focused').should.equal('bold')
    await format.read('tabStop').should.equal('bold')
    await format.press('ArrowRight')
    // past the disabled item
    await format.read('focused').should.equal('underline')
    await format.press('ArrowRight')
    // round to the first
    await format.read('focused').should.equal('bold')
    await format.press('ArrowLeft')
    await format.read('focused').should.equal('underline')
    await format.press('ArrowDown')
    // a horizontal group ignores up and down
    await format.read('focused').should.equal('underline')
    await format.press('Home')
    await format.read('focused').should.equal('bold')
    await format.press('End')
    await format.read('focused').should.equal('underline')
    await tab()
    // Tab leaves the group in one step
    await new FixtureHarness('after').isFocusedAt().should.be.true()
    await tab({ shift: true })
    // and comes back to the item focused last
    await format.read('focused').should.equal('underline')
    await a11yAudit()
  })

  test('Tab enters on the pressed item', async function () {
    await render(
      <template>
        <ToggleGroup @type="single" @defaultValue="center" aria-label="Align" as |g|>
          <g.Item @value="left">Left</g.Item>
          <g.Item @value="center">Center</g.Item>
          <g.Item @value="right">Right</g.Item>
        </ToggleGroup>
      </template>,
    )
    await tab()
    await new ToggleGroupHarness().read('focused').should.equal('center')
    await a11yAudit()
  })

  test('RTL: left and right swap', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ToggleGroup @type="multiple" @orientation="horizontal" aria-label="Format" as |g|>
            <g.Item @value="bold">Bold</g.Item>
            <g.Item @value="italic">Italic</g.Item>
          </ToggleGroup>
        </DirectionProvider>
      </template>,
    )
    const format = new ToggleGroupHarness()
    await format.focus('bold')
    await format.press('ArrowLeft')
    // right to left, the left arrow moves forward
    await format.read('focused').should.equal('italic')
    await a11yAudit()
  })

  test('disabled: no item can be pressed or focused', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" @disabled={{true}} aria-label="Format" as |g|>
          <g.Item @value="bold">Bold</g.Item>
          <g.Item @value="italic">Italic</g.Item>
        </ToggleGroup>
      </template>,
    )
    const format = new ToggleGroupHarness()
    await format.read('isDisabled').should.be.true()
    await format.read('isDisabled', 'bold').should.be.true()
    for (const item of format.items) {
      await the((item as HTMLButtonElement).disabled).should.be.true()
      await format.attributeOf(item, 'data-disabled').should.not.be.null()
    }
    await format.toggle('bold').catch(() => undefined)
    await format.read('value').should.eql([])
    await a11yAudit()
  })

  test('@rovingFocus={{false}}: each item is its own tab stop', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" @rovingFocus={{false}} aria-label="Format" as |g|>
          <g.Item @value="bold">Bold</g.Item>
          <g.Item @value="italic">Italic</g.Item>
        </ToggleGroup>
      </template>,
    )
    const format = new ToggleGroupHarness()
    await format.attributeOf('element', 'tabindex').should.be.null()
    await tab()
    await tab()
    // Tab visits every item
    await format.read('focused').should.equal('italic')
    await a11yAudit()
  })

  test('g.item puts the same behaviour on an element of your own', async function () {
    await render(
      <template>
        <ToggleGroup @type="multiple" aria-label="Format" as |g|>
          <g.Item @value="bold">Bold</g.Item>
          <button type="button" {{g.item value="italic"}}>Italic</button>
        </ToggleGroup>
      </template>,
    )
    const format = new ToggleGroupHarness()
    await format.read('itemValues').should.eql(['bold', 'italic'])
    await format.toggle('italic')
    await format.read('value').should.eql(['italic'])
    await format.focus('bold')
    await format.press('ArrowRight')
    // it is in the roving focus too
    await format.read('focused').should.equal('italic')
    await a11yAudit()
  })
})
