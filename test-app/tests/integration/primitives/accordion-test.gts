import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Accordion } from '@ember-joinery/primitives/accordion'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AccordionHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const ITEMS = [
  { value: 'shipping', title: 'Shipping', content: 'Standard, express and overnight.' },
  { value: 'returns', title: 'Returns', content: 'Within 30 days.' },
  { value: 'support', title: 'Support', content: 'Email, chat or phone.' },
]

module('Integration | primitives | accordion', function (hooks) {
  setupRenderingTest(hooks)

  test('each item is a heading with a trigger that controls its region', async function () {
    await render(
      <template>
        <Accordion @type="single" @name="faq" as |acc|>
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness('faq')
    await faq.read('itemValues').should.eql(['shipping', 'returns', 'support'])
    await faq.read('titles').should.eql(['Shipping', 'Returns', 'Support'])
    // nothing is open to start
    await faq.read('openValues').should.eql([])
    await faq.read('orientation').should.equal('vertical')

    const trigger = faq.trigger('shipping')
    const content = faq.content('shipping')
    await faq.tagNameOf(faq.header('shipping')).should.equal('h3')
    await faq.attributeOf(faq.header('shipping'), 'data-state').should.equal('closed')
    await faq.tagNameOf(trigger).should.equal('button')
    await faq.attributeOf(trigger, 'type').should.equal('button')
    await faq.attributeOf(trigger, 'aria-expanded').should.equal('false')
    await faq.attributeOf(trigger, 'id').should.not.be.null()
    await faq.attributeOf(trigger, 'aria-controls').should.equal(content.id)
    await faq.attributeOf(trigger, 'data-orientation').should.equal('vertical')
    await faq.attributeOf(content, 'role').should.equal('region')
    await faq.attributeOf(content, 'aria-labelledby').should.equal(trigger.id)
    await faq.attributeOf(content, 'hidden').should.not.be.null()
    await faq.textOf(content).should.equal('')
    await faq.attributeOf(faq.item('shipping'), 'data-state').should.equal('closed')
    await faq.attributeOf(faq.item('shipping'), 'data-orientation').should.equal('vertical')
    // the accordion's size variables read the collapsible's
    await the(content.style.getPropertyValue('--radix-accordion-content-height')).should.equal(
      'var(--radix-collapsible-content-height)',
    )
    await a11yAudit()
  })

  test('single: opening an item closes the one open before, and the open one stays open', async function () {
    const values: string[] = []
    const heard = (value: string) => values.push(value)
    await render(
      <template>
        <Accordion @type="single" @defaultValue="shipping" @onValueChange={{heard}} as |acc|>
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    // @defaultValue
    await faq.read('openValues').should.eql(['shipping'])
    await faq.read('text', 'shipping').should.equal('Standard, express and overnight.')
    // the open trigger is aria-disabled: it cannot close it
    await faq.read('isLocked', 'shipping').should.be.true()

    await faq.toggle('shipping')
    // without @collapsible it stays open
    await faq.read('openValues').should.eql(['shipping'])

    await faq.toggle('returns')
    await faq.read('openValues').should.eql(['returns'])
    await faq.read('isShown', 'shipping').should.be.false()
    await faq.read('isLocked', 'shipping').should.be.false()
    await faq.read('isLocked', 'returns').should.be.true()
    // @onValueChange hears the new value
    await the(values).should.eql(['returns'])
    await a11yAudit()
  })

  test('single and @collapsible: the open item closes, leaving none', async function () {
    const values: string[] = []
    const heard = (value: string) => values.push(value)
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} @onValueChange={{heard}} as |acc|>
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    await faq.open('support')
    // it can close
    await faq.read('isLocked', 'support').should.be.false()
    await faq.close('support')
    await faq.read('openValues').should.eql([])
    // closed, the value is ''
    await the(values).should.eql(['support', ''])
    await a11yAudit()
  })

  test('multiple: any number open, from an array', async function () {
    const values: string[][] = []
    const heard = (value: string[]) => values.push(value)
    await render(
      <template>
        <Accordion
          @type="multiple"
          @defaultValue={{array "shipping"}}
          @onValueChange={{heard}}
          as |acc|
        >
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    await faq.read('openValues').should.eql(['shipping'])
    await faq.open('support')
    await faq.read('openValues').should.eql(['shipping', 'support'])
    // every item can close
    await faq.read('isLocked', 'shipping').should.be.false()
    await faq.close('shipping')
    await faq.read('openValues').should.eql(['support'])
    await the(values).should.eql([['shipping', 'support'], ['support']])
    await a11yAudit()
  })

  test('controlled: @value is the state, and @onValueChange asks to change it', async function () {
    class State {
      @tracked single = 'returns'
      @tracked multiple: string[] = []
      asked: unknown[] = []
      setSingle = (value: string) => this.asked.push(value)
      setMultiple = (value: string[]) => {
        this.asked.push(value)
        this.multiple = value
      }
    }
    const state = new State()
    await render(
      <template>
        <Accordion
          @type="single"
          @name="single"
          @value={{state.single}}
          @onValueChange={{state.setSingle}}
          as |acc|
        >
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
        <Accordion
          @type="multiple"
          @name="multiple"
          @value={{state.multiple}}
          @onValueChange={{state.setMultiple}}
          as |acc|
        >
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const single = new AccordionHarness('single')
    await single.read('openValues').should.eql(['returns'])
    await single.toggle('shipping')
    // it asks
    await the(state.asked).should.eql(['shipping'])
    // but follows @value
    await single.read('openValues').should.eql(['returns'])
    state.single = 'shipping'
    await settled()
    await single.read('openValues').should.eql(['shipping'])

    const multiple = new AccordionHarness('multiple')
    await multiple.toggle('support')
    await multiple.toggle('returns')
    await multiple.read('openValues').should.eql(['returns', 'support'])
    // in the order they opened
    await the(state.multiple).should.eql(['support', 'returns'])
    await a11yAudit()
  })

  test('disabled: an item, or the whole accordion, cannot be opened', async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} @name="item" as |acc|>
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} @disabled={{if (eq item.value "returns") true}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
        <Accordion @type="multiple" @disabled={{true}} @name="all" as |acc|>
          <acc.Item @value="one" as |i|>
            <i.Header as |h|><h.Trigger>One</h.Trigger></i.Header>
            <i.Content>First.</i.Content>
          </acc.Item>
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness('item')
    await faq.read('isDisabled', 'returns').should.be.true()
    await faq.read('isDisabled', 'shipping').should.be.false()
    await faq.attributeOf(faq.item('returns'), 'data-disabled').should.equal('')
    await faq.attributeOf(faq.header('returns'), 'data-disabled').should.equal('')
    await faq.attributeOf(faq.content('returns'), 'data-disabled').should.equal('')
    await faq.toggle('returns').catch(() => undefined)
    await faq.read('openValues').should.eql([])

    const all = new AccordionHarness('all')
    // the accordion's @disabled disables every item
    await all.read('isDisabled', 'one').should.be.true()
    await all.toggle('one').catch(() => undefined)
    await all.read('openValues').should.eql([])
    await a11yAudit()
  })

  test('keyboard: the arrows move between triggers and wrap, Home and End go to the ends, disabled ones are passed over', async function () {
    await render(
      <template>
        <button id="before" type="button" data-test-before>Before</button>
        <Accordion @type="single" @collapsible={{true}} as |acc|>
          <acc.Item @value="one" as |i|>
            <i.Header as |h|><h.Trigger>One</h.Trigger></i.Header>
            <i.Content><a href="#one" data-test-link>Link</a></i.Content>
          </acc.Item>
          <acc.Item @value="two" @disabled={{true}} as |i|>
            <i.Header as |h|><h.Trigger>Two</h.Trigger></i.Header>
            <i.Content>Second.</i.Content>
          </acc.Item>
          <acc.Item @value="three" as |i|>
            <i.Header as |h|><h.Trigger>Three</h.Trigger></i.Header>
            <i.Content>Third.</i.Content>
          </acc.Item>
          <acc.Item @value="four" as |i|>
            <i.Header as |h|><h.Trigger>Four</h.Trigger></i.Header>
            <i.Content>Fourth.</i.Content>
          </acc.Item>
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    await new FixtureHarness('before').locate().focus()
    await tab()
    // every trigger is in the tab order
    await faq.read('focused').should.equal('one')
    await tab()
    // but a disabled one
    await faq.read('focused').should.equal('three')

    await faq.focus('one')
    // the accordion takes the key
    await faq.read('press', 'ArrowDown').should.be.true()
    // ArrowDown passes over the disabled item
    await faq.read('focused').should.equal('three')
    await faq.press('ArrowDown')
    await faq.read('focused').should.equal('four')
    await faq.press('ArrowDown')
    // and wraps round
    await faq.read('focused').should.equal('one')
    await faq.press('ArrowUp')
    // ArrowUp wraps back
    await faq.read('focused').should.equal('four')
    await faq.press('Home')
    await faq.read('focused').should.equal('one')
    await faq.press('End')
    await faq.read('focused').should.equal('four')
    await faq.press('ArrowRight')
    // left and right do nothing when vertical
    await faq.read('focused').should.equal('four')

    await faq.toggle('one')
    await faq.focus('one')
    await tab()
    // Tab goes into the open content
    await new FixtureHarness('link').isFocusedAt().should.be.true()
    // a key from inside the content is left alone
    await faq.read('press', 'ArrowDown').should.be.false()
    await a11yAudit()
  })

  test('keyboard: horizontal, left and right move, and swap right to left', async function () {
    await render(
      <template>
        <Accordion @type="single" @orientation="horizontal" @name="ltr" as |acc|>
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
        <DirectionProvider @dir="rtl">
          <Accordion @type="single" @orientation="horizontal" @name="rtl" as |acc|>
            {{#each ITEMS as |item|}}
              <acc.Item @value={{item.value}} as |i|>
                <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
                <i.Content>{{item.content}}</i.Content>
              </acc.Item>
            {{/each}}
          </Accordion>
        </DirectionProvider>
        <Accordion @type="single" @orientation="horizontal" @dir="rtl" @name="dir" as |acc|>
          {{#each ITEMS as |item|}}
            <acc.Item @value={{item.value}} as |i|>
              <i.Header as |h|><h.Trigger>{{item.title}}</h.Trigger></i.Header>
              <i.Content>{{item.content}}</i.Content>
            </acc.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const ltr = new AccordionHarness('ltr')
    await ltr.read('orientation').should.equal('horizontal')
    await ltr.focus('shipping')
    await ltr.press('ArrowRight')
    await ltr.read('focused').should.equal('returns')
    await ltr.press('ArrowLeft')
    await ltr.read('focused').should.equal('shipping')
    await ltr.press('ArrowDown')
    // up and down do nothing when horizontal
    await ltr.read('focused').should.equal('shipping')

    const rtl = new AccordionHarness('rtl')
    await rtl.focus('shipping')
    await rtl.press('ArrowLeft')
    // right to left, the left arrow moves on
    await rtl.read('focused').should.equal('returns')
    await rtl.press('ArrowRight')
    await rtl.read('focused').should.equal('shipping')

    const dir = new AccordionHarness('dir')
    await dir.focus('shipping')
    await dir.press('ArrowLeft')
    // @dir decides the same
    await dir.read('focused').should.equal('returns')
    await a11yAudit()
  })

  test("ember-primitives' shape: the header yields the trigger, the item yields isExpanded, and @as picks the heading level", async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} as |acc|>
          <acc.Item @value="one" as |item|>
            <item.Header @as="h2" as |header|>
              <header.Trigger>One {{if item.isExpanded "(open)"}}</header.Trigger>
            </item.Header>
            <item.Content>First.</item.Content>
          </acc.Item>
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    await faq.tagNameOf(faq.header('one')).should.equal('h2')
    await faq.open('one')
    await faq.read('title', 'one').should.equal('One (open)')
    await a11yAudit()
  })

  test('the trigger modifier makes your own element the trigger, and the yields follow the state', async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} as |acc|>
          <acc.Item @value="one" as |item|>
            <h3><button class="mine" {{item.trigger}}>One</button></h3>
            <item.Content>First.</item.Content>
            <output data-test-output>{{if item.isOpen "open" "closed"}}</output>
          </acc.Item>
          <acc.Item @value="two" as |item|>
            <item.Header as |h|><h.Trigger>Two</h.Trigger></item.Header>
            <item.Content>Second.</item.Content>
          </acc.Item>
          <p id="value" data-test-value>{{acc.value}}</p>
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    await faq.classesOf(faq.trigger('one')).should.include('mine')
    await faq.attributeOf(faq.trigger('one'), 'type').should.equal('button')
    await faq.toggle('one')
    await faq.read('isOpen', 'one').should.be.true()
    await new FixtureHarness('output').textOf().should.equal('open')
    await new FixtureHarness('value').textOf().should.equal('one')

    await faq.focus('one')
    await faq.press('ArrowDown')
    // your own trigger takes part in the arrow keys
    await faq.read('focused').should.equal('two')
    await a11yAudit()
  })

  test('nested accordions keep their keys to themselves', async function () {
    await render(
      <template>
        <Accordion @type="single" @defaultValue="outer-one" @name="outer" as |acc|>
          <acc.Item @value="outer-one" as |i|>
            <i.Header as |h|><h.Trigger>Outer one</h.Trigger></i.Header>
            <i.Content>
              <Accordion @type="single" @name="inner" as |b|>
                <b.Item @value="inner-one" as |j|>
                  <j.Header as |h|><h.Trigger>Inner one</h.Trigger></j.Header>
                  <j.Content>Deep.</j.Content>
                </b.Item>
                <b.Item @value="inner-two" as |j|>
                  <j.Header as |h|><h.Trigger>Inner two</h.Trigger></j.Header>
                  <j.Content>Deeper.</j.Content>
                </b.Item>
              </Accordion>
            </i.Content>
          </acc.Item>
          <acc.Item @value="outer-two" as |i|>
            <i.Header as |h|><h.Trigger>Outer two</h.Trigger></i.Header>
            <i.Content>Second.</i.Content>
          </acc.Item>
        </Accordion>
      </template>,
    )
    const outer = new AccordionHarness('outer')
    const inner = outer.find(AccordionHarness, 'inner')
    // its own items only
    await outer.read('itemValues').should.eql(['outer-one', 'outer-two'])
    await inner.read('itemValues').should.eql(['inner-one', 'inner-two'])

    await inner.focus('inner-one')
    await inner.press('ArrowDown')
    await inner.read('focused').should.equal('inner-two')
    await inner.press('ArrowDown')
    // it wraps within the inner accordion
    await inner.read('focused').should.equal('inner-one')
    await outer.read('focused').should.be.null()
    await a11yAudit()
  })
})

function eq(a: unknown, b: unknown): boolean {
  return a === b
}
