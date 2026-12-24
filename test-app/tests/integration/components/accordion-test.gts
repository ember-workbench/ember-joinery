import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChevronDown, ChevronUp, Minus, Plus } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Accordion } from '@ember-joinery/ember'
import { AccordionHarness, IconHarness, the } from '@ember-joinery/test-support'
import { Faq } from 'test-app/tests/helpers/harnesses/components/accordion'

const MORE = [
  { value: 'billing', title: 'How does billing work?', content: 'Monthly or annually.' },
  { value: 'security', title: 'Is my data secure?', content: 'Encrypted at rest.' },
  { value: 'integrations', title: 'What integrations do you support?', content: 'Slack and more.' },
]

const ITEMS = [
  { value: 'shipping', title: 'What are your shipping options?', content: 'Standard and express.' },
  { value: 'returns', title: 'What is your return policy?', content: 'Within 30 days.' },
  { value: 'support', title: 'How can I contact support?', content: 'Email, chat or phone.' },
]

/** The paths a lucide icon draws. */
function paths(icon: unknown): string {
  const elements = (icon as [string, object, [string, { d?: string }][]])[2]
  return elements
    .filter(([tag]) => tag === 'path')
    .map(([, attributes]) => attributes.d)
    .join(' ')
}

/** Resolves on the next animation frame, after which content that opens animates. */
const nextFrame = () => new Promise(resolve => requestAnimationFrame(resolve))

/** Waits for the element's animations to finish. */
async function animated(element: Element): Promise<void> {
  await Promise.all(element.getAnimations().map(animation => animation.finished))
}

module('Integration | components | accordion', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's slots and classes on every part", async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} @defaultValue="shipping" as |accordion|>
          {{#each ITEMS as |item|}}
            <accordion.Item @value={{item.value}} as |i|>
              <i.Trigger>{{item.title}}</i.Trigger>
              <i.Content>{{item.content}}</i.Content>
            </accordion.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new Faq()
    await faq.classesOf('element').should.include('jn-accordion')
    await faq.attributeOf('element', 'data-slot').should.equal('accordion')
    await faq.attributeOf('element', 'data-orientation').should.equal('vertical')
    const item = faq.item('shipping')
    await faq.classesOf(item).should.include('jn-accordion-item')
    await faq.attributeOf(item, 'data-slot').should.equal('accordion-item')
    await faq.attributeOf(item, 'data-state').should.equal('open')
    await faq.tagNameOf(faq.header('shipping')).should.equal('h3')
    await faq.classesOf(faq.header('shipping')).should.include('jn-accordion-header')
    const trigger = faq.trigger('shipping')
    await faq.tagNameOf(trigger).should.equal('button')
    await faq.classesOf(trigger).should.include('jn-accordion-trigger')
    await faq.classesOf(trigger).should.include('group/accordion-trigger')
    await faq.attributeOf(trigger, 'data-slot').should.equal('accordion-trigger')
    await faq.attributeOf(trigger, 'aria-expanded').should.equal('true')
    const icons = faq.slotIconsOf('shipping')
    // two icons, as upstream: down while closed, up while open
    await the(icons).should.have.length(2)
    await faq.classesOf(icons[0]!).should.include('jn-accordion-trigger-icon')
    await faq.classesOf(icons[1]!).should.include('jn-accordion-trigger-icon')
    // lucide's chevron-down
    await faq.read('drawn', icons[0]).should.equal(paths(ChevronDown))
    // and chevron-up
    await faq.read('drawn', icons[1]).should.equal(paths(ChevronUp))

    const content = faq.content('shipping')
    await faq.classesOf(content).should.include('jn-accordion-content')
    await faq.attributeOf(content, 'data-slot').should.equal('accordion-content')
    await faq.attributeOf(content, 'role').should.equal('region')
    await faq.classesOf(faq.innerOf('shipping')).should.include('jn-accordion-content-inner')
    await faq.read('titles').should.eql(ITEMS.map(item => item.title))
    await faq.read('text', 'shipping').should.equal('Standard and express.')
    await a11yAudit()
  })

  test('its style sheet lays it out and styles it, without Tailwind', async function () {
    await render(
      <template>
        <Accordion @type="single" @defaultValue="shipping" as |accordion|>
          {{#each ITEMS as |item|}}
            <accordion.Item @value={{item.value}} @disabled={{isReturns item.value}} as |i|>
              <i.Trigger>{{item.title}}</i.Trigger>
              <i.Content>{{item.content}}</i.Content>
            </accordion.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new Faq()

    // flex flex-col
    await faq.styleOf('element', 'display').should.equal('flex')
    await faq.styleOf('element', 'flex-direction').should.equal('column')
    // not-last:border-b
    await faq.styleOf(faq.item('shipping'), 'border-bottom-width').should.equal('1px')
    // but the last
    await faq.styleOf(faq.item('support'), 'border-bottom-width').should.equal('0px')
    await faq.styleOf(faq.header('shipping'), 'display').should.equal('flex')
    // a heading with no margin
    await faq.styleOf(faq.header('shipping'), 'margin-top').should.equal('0px')

    const trigger = faq.trigger('shipping')
    // text-sm
    await faq.styleOf(trigger, 'font-size').should.equal('14px')
    // font-medium
    await faq.styleOf(trigger, 'font-weight').should.equal('500')
    // py-2.5
    await faq.styleOf(trigger, 'padding-top').should.equal('10px')
    await faq.styleOf(trigger, 'text-align').should.equal('start')
    // flex-1
    await faq.styleOf(trigger, 'flex-grow').should.equal('1')
    // rounded-lg
    await faq.styleOf(trigger, 'border-top-left-radius').should.equal('10px')

    const [down, up] = faq.iconsOf('shipping')
    // the icons are size-4
    await faq.styleOf(down!, 'width').should.equal('16px')
    // open, the down chevron is hidden
    await faq.styleOf(down!, 'display').should.equal('none')
    // and the up chevron shows
    await faq.styleOf(up!, 'display').should.not.equal('none')
    const closed = faq.iconsOf('support')
    // closed, the down chevron shows
    await faq.styleOf(closed[0]!, 'display').should.not.equal('none')
    // and the up chevron is hidden
    await faq.styleOf(closed[1]!, 'display').should.equal('none')
    // ms-auto pushes it to the end
    await the(Number.parseFloat(await faq.styleOf(up!, 'margin-left'))).should.be.above(0)
    await faq.styleOf(up!, 'margin-right').should.equal('0px')

    const content = faq.content('shipping')
    await faq.styleOf(content, 'overflow').should.equal('hidden')
    await faq.styleOf(content, 'font-size').should.equal('14px')
    const inner = faq.innerOf('shipping')
    // pb-2.5
    await faq.styleOf(inner, 'padding-bottom').should.equal('10px')
    const innerBox = await faq.boxOf(inner)
    await faq.styleOf(inner, 'height').should.equal(`${innerBox.height * 2}px`)

    // disabled:opacity-50
    await faq.styleOf(faq.trigger('returns'), 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('it animates open and shut from the measured height', async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} as |accordion|>
          {{#each ITEMS as |item|}}
            <accordion.Item @value={{item.value}} as |i|>
              <i.Trigger>{{item.title}}</i.Trigger>
              <i.Content>{{item.content}}</i.Content>
            </accordion.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new Faq()
    await nextFrame()
    await faq.open('returns')
    const content = faq.content('returns')
    // data-open:animate-accordion-down
    await faq.styleOf(content, 'animation-name').should.equal('accordion-down')
    const height = content.style.getPropertyValue('--radix-collapsible-content-height')
    // measured: the height ends in px
    await the(height).should.match(/px$/)
    // the inner box takes the measured height, as upstream
    await faq.styleOf(faq.innerOf('returns'), 'height').should.equal(height)
    await animated(content)

    faq.trigger('returns').click()
    await rerender()
    await faq.styleOf(content, 'animation-name').should.equal('accordion-up')
    // shown while it animates shut
    await faq.read('isShown', 'returns').should.be.true()
    await settled()
    // and hidden after
    await faq.read('isShown', 'returns').should.be.false()
    await a11yAudit()
  })

  test('uncontrolled and controlled, single and multiple', async function () {
    class State {
      @tracked value = 'integrations'
      setValue = (value: string) => (this.value = value)
    }
    const state = new State()
    await render(
      <template>
        <Accordion @type="multiple" @defaultValue={{array "shipping"}} @name="multiple" as |a|>
          {{#each ITEMS as |item|}}
            <a.Item @value={{item.value}} as |i|>
              <i.Trigger>{{item.title}}</i.Trigger>
              <i.Content>{{item.content}}</i.Content>
            </a.Item>
          {{/each}}
        </Accordion>
        <Accordion
          @type="single"
          @value={{state.value}}
          @onValueChange={{state.setValue}}
          @name="controlled"
          as |a|
        >
          {{#each MORE as |item|}}
            <a.Item @value={{item.value}} as |i|>
              <i.Trigger>{{item.title}}</i.Trigger>
              <i.Content>{{item.content}}</i.Content>
            </a.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const multiple = new AccordionHarness('multiple')
    await multiple.open('returns')
    await multiple.read('openValues').should.eql(['shipping', 'returns'])

    const controlled = new AccordionHarness('controlled')
    await controlled.read('openValues').should.eql(['integrations'])
    await controlled.toggle('billing')
    await the(state.value).should.equal('billing')
    await controlled.read('openValues').should.eql(['billing'])
    state.value = 'security'
    await settled()
    // it follows @value
    await controlled.read('openValues').should.eql(['security'])
    await a11yAudit()
  })

  test('keyboard: the arrows, Home and End move between the triggers', async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} as |a|>
          {{#each ITEMS as |item|}}
            <a.Item @value={{item.value}} as |i|>
              <i.Trigger>{{item.title}}</i.Trigger>
              <i.Content>{{item.content}}</i.Content>
            </a.Item>
          {{/each}}
        </Accordion>
      </template>,
    )
    const faq = new AccordionHarness()
    await faq.focus('shipping')
    await faq.press('ArrowDown')
    await faq.read('focused').should.equal('returns')
    await faq.press('End')
    await faq.read('focused').should.equal('support')
    await faq.press('ArrowDown')
    // it wraps
    await faq.read('focused').should.equal('shipping')
    await faq.press('ArrowUp')
    await faq.read('focused').should.equal('support')
    await faq.press('Home')
    await faq.read('focused').should.equal('shipping')
    await a11yAudit()
  })

  test('RTL: the text starts on the right and the chevron sits at the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Accordion @type="single" @defaultValue="item-1" as |a|>
            <a.Item @value="item-1" as |i|>
              <i.Trigger>كيف يمكنني إعادة تعيين كلمة المرور؟</i.Trigger>
              <i.Content>انقر على نسيت كلمة المرور.</i.Content>
            </a.Item>
          </Accordion>
        </DirectionProvider>
      </template>,
    )
    const faq = new Faq()
    const trigger = faq.trigger('item-1')
    await faq.styleOf(trigger, 'direction').should.equal('rtl')
    const icon = faq.iconsOf('item-1').find(svg => getComputedStyle(svg).display !== 'none')!
    const box = await faq.boxOf(trigger)
    const iconBox = await faq.boxOf(icon)
    // the chevron is at the left, the inline end
    await the(iconBox.left).should.be.below(box.left + box.width / 2)
    // ms-auto is margin-right
    await the(Number.parseFloat(await faq.styleOf(icon, 'margin-right'))).should.be.above(0)
    await faq.styleOf(icon, 'margin-left').should.equal('0px')
    await a11yAudit()
  })

  test('arguments: icons, the heading, @as, class, and the trigger modifier', async function () {
    await render(
      <template>
        <Accordion @type="single" @collapsible={{true}} @as="section" class="mine" as |a|>
          <a.Item @value="one" class="item" as |i|>
            <i.Trigger @icon={{Plus}} @openIcon={{Minus}} @headingAs="h2" class="trigger">
              One
            </i.Trigger>
            <i.Content class="inner">First.</i.Content>
          </a.Item>
          <a.Item @value="two" as |i|>
            <h3 class="flex"><button type="button" {{i.trigger}}>Two</button></h3>
            <i.Content>Second.</i.Content>
          </a.Item>
        </Accordion>
      </template>,
    )
    const faq = new Faq()
    await faq.tagNameOf('element').should.equal('section')
    await faq.classesOf('element').should.include('mine')
    await faq.classesOf('element').should.include('jn-accordion')
    await faq.classesOf(faq.item('one')).should.include('item')
    await faq.classesOf(faq.item('one')).should.include('jn-accordion-item')
    await faq.tagNameOf(faq.header('one')).should.equal('h2')
    await faq.classesOf(faq.trigger('one')).should.include('trigger')
    await faq.classesOf(faq.trigger('one')).should.include('jn-accordion-trigger')
    const icons = faq.iconsOf('one')
    // @icon
    await faq.read('drawn', icons[0]).should.equal(paths(Plus))
    // @openIcon
    await faq.read('drawn', icons[1]).should.equal(paths(Minus))
    await new IconHarness({ within: faq.trigger('one') }).read('isDecorative').should.be.true()

    await faq.open('one')
    // class goes on the inner element, as upstream's className
    await faq.classesOf(faq.innerOf('one')).should.include('inner')
    await faq.classesOf(faq.content('one')).should.not.include('inner')

    const own = faq.trigger('two')
    await faq.classesOf(own).should.include('jn-accordion-trigger')
    await faq.classesOf(own).should.include('group/accordion-trigger')
    await faq.attributeOf(own, 'data-slot').should.equal('accordion-trigger')
    await faq.toggle('two')
    await faq.read('isOpen', 'two').should.be.true()
    // single: the other closed
    await faq.read('isOpen', 'one').should.be.false()
    await faq.read('text', 'two').should.equal('Second.')
    await a11yAudit()
  })
})

function isReturns(value: string): boolean {
  return value === 'returns'
}
