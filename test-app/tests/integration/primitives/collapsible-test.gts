import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Collapsible } from '@ember-joinery/primitives/collapsible'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CollapsibleHarness, tab, tabOrder, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** An exit animation keyed off data-state, as shadcn's styles key theirs. */
const Animations = <template>
  <style>
    @keyframes test-collapse {
      from {
        height: var(--radix-collapsible-content-height);
      }
      to {
        height: 0;
      }
    }
    .collapsing {
      overflow: hidden;
    }
    .collapsing[data-state="closed"] {
      animation: test-collapse 150ms;
    }
  </style>
</template>

const wait = (ms: number) => new Promise(resolve => setTimeout(resolve, ms))

module('Integration | primitives | collapsible', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a trigger that controls its content, closed to start', async function () {
    await render(
      <template>
        <Collapsible @name="faq" as |c|>
          <c.Trigger>Can I use this in my project?</c.Trigger>
          <c.Content>Yes. Free to use for personal and commercial projects.</c.Content>
        </Collapsible>
      </template>,
    )
    const faq = new CollapsibleHarness('faq')

    await faq.tagNameOf().should.equal('div')
    await faq.attributeOf('element', 'data-state').should.equal('closed')
    await faq.attributeOf('element', 'data-disabled').should.be.null()
    await faq.tagNameOf('trigger').should.equal('button')
    await faq.attributeOf('trigger', 'type').should.equal('button')
    await faq.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await faq.attributeOf('trigger', 'data-state').should.equal('closed')
    await faq.read('isOpen').should.be.false()
    await faq.read('isShown').should.be.false()
    await faq.read('isDisabled').should.be.false()
    await faq.read('label').should.equal('Can I use this in my project?')

    const content = faq.content!
    // the content's element is there while closed, as Radix's
    await the(Boolean(content)).should.be.true()
    // the trigger's aria-controls names it
    await faq.read('controlsContent').should.be.true()
    await faq.attributeOf(content, 'hidden').should.not.be.null()
    await faq.attributeOf(content, 'data-state').should.equal('closed')
    await faq.textOf(content).should.equal('')
    // and empty
    await faq.read('text').should.equal('')
    await a11yAudit()
  })

  test('uncontrolled: the trigger opens and closes it, and @defaultOpen starts it open', async function () {
    const changes: boolean[] = []
    const heard = (open: boolean) => changes.push(open)
    await render(
      <template>
        <Collapsible @name="closed" @onOpenChange={{heard}} as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content><p>The details.</p></c.Content>
        </Collapsible>
        <Collapsible @name="open" @defaultOpen={{true}} as |c|>
          <c.Trigger>More</c.Trigger>
          <c.Content>More details.</c.Content>
        </Collapsible>
      </template>,
    )
    const closed = new CollapsibleHarness('closed')
    await closed.toggle()
    await closed.read('isOpen').should.be.true()
    await closed.read('isShown').should.be.true()
    await closed.read('text').should.equal('The details.')
    await closed.attributeOf('element', 'data-state').should.equal('open')
    await closed.attributeOf('content', 'data-state').should.equal('open')
    await closed.attributeOf('content', 'hidden').should.be.null()

    await closed.close()
    await closed.read('isOpen').should.be.false()
    await closed.read('isShown').should.be.false()
    await closed.attributeOf('content', 'hidden').should.not.be.null()
    await closed.textOf('content').should.equal('')
    // @onOpenChange hears each change
    await the(changes).should.eql([true, false])

    const open = new CollapsibleHarness('open')
    // @defaultOpen
    await open.read('isOpen').should.be.true()
    await open.read('text').should.equal('More details.')
    await open.toggle()
    await open.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('controlled: @open is the state, and @onOpenChange asks to change it', async function () {
    class State {
      @tracked open = false
      asked: boolean[] = []
      onOpenChange = (open: boolean) => this.asked.push(open)
    }
    const state = new State()
    await render(
      <template>
        <Collapsible @open={{state.open}} @onOpenChange={{state.onOpenChange}} as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content>The details.</c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    await details.toggle()
    // it asks to open
    await the(state.asked).should.eql([true])
    // but stays as the caller has it
    await details.read('isOpen').should.be.false()

    state.open = true
    await settled()
    // and follows @open
    await details.read('isOpen').should.be.true()
    await details.read('text').should.equal('The details.')

    await details.toggle()
    await the(state.asked).should.eql([true, false])
    await details.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('@disabled: the trigger is disabled, every part says so, and clicks do nothing', async function () {
    await render(
      <template>
        <Collapsible @disabled={{true}} as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content>The details.</c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    await details.read('isDisabled').should.be.true()
    await details.attributeOf('trigger', 'disabled').should.not.be.null()
    await details.attributeOf('trigger', 'data-disabled').should.equal('')
    await details.attributeOf('element', 'data-disabled').should.equal('')
    await details.attributeOf('content', 'data-disabled').should.equal('')

    await details.toggle().catch(() => undefined)
    await details.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the trigger modifier makes your own element the trigger', async function () {
    await render(
      <template>
        <form>
          <Collapsible @name="button" as |c|>
            <button class="mine" {{c.trigger}}>Toggle</button>
            <c.Content>Shown.</c.Content>
          </Collapsible>
          <Collapsible @name="submit" as |c|>
            <button type="submit" {{c.trigger}}>Send</button>
            <c.Content>Sent.</c.Content>
          </Collapsible>
        </form>
      </template>,
    )
    const mine = new CollapsibleHarness('button')
    await mine.classesOf('trigger').should.include('mine')
    await mine.attributeOf('trigger', 'aria-expanded').should.equal('false')
    // a button without a type never submits
    await mine.attributeOf('trigger', 'type').should.equal('button')
    await mine.read('controlsContent').should.be.true()
    await mine.toggle()
    await mine.read('isOpen').should.be.true()
    await mine.read('text').should.equal('Shown.')

    const submit = new CollapsibleHarness('submit')
    // its own type stays
    await submit.attributeOf('trigger', 'type').should.equal('submit')
    await a11yAudit()
  })

  test('@as renders other tags, and attributes go on each part', async function () {
    await render(
      <template>
        <Collapsible @as="section" class="root" aria-label="Order" as |c|>
          <c.Trigger class="trigger">Order #4189</c.Trigger>
          <c.Content @as="ul" class="content"><li>Shipped</li></c.Content>
        </Collapsible>
      </template>,
    )
    const order = new CollapsibleHarness()
    await order.tagNameOf().should.equal('section')
    await order.classesOf().should.include('root')
    await order.classesOf('trigger').should.include('trigger')
    await order.tagNameOf('content').should.equal('ul')
    await order.classesOf('content').should.include('content')
    await order.open()
    await order.read('text').should.equal('Shipped')
    await a11yAudit()
  })

  test('keyboard: the trigger is a native button in the tab order; closed content is not', async function () {
    await render(
      <template>
        <button id="before" type="button" data-test-before>Before</button>
        <Collapsible as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content><a href="#more" data-test-more>More details</a></c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    // a native <button>: the browser opens it on Enter and Space (APG Disclosure)
    await the(Boolean(details.trigger instanceof HTMLButtonElement)).should.be.true()
    await fixture('before').locate().focus()
    await tab()
    // Tab reaches the trigger
    await details.isFocusedAt('trigger').should.be.true()
    // nothing inside the closed content takes focus
    await the(
      tabOrder().some(element => element.getAttribute('href') === '#more'),
    ).should.be.false()

    await details.toggle()
    // focus stays on the trigger
    await details.isFocusedAt('trigger').should.be.true()
    await tab()
    // Tab goes on into the open content
    await fixture('more').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('it stays shown through its exit animation, measured for it, and is hidden after', async function () {
    await render(
      <template>
        <Animations />
        <Collapsible as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content class="collapsing"><div style="height: 40px">The details.</div></c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    const content = details.content!
    const height = () => content.style.getPropertyValue('--radix-collapsible-content-height')
    // nothing to measure while closed
    await the(height()).should.equal('')

    await details.open()
    // opened, it is measured into the height variable
    await the(height()).should.equal('40px')
    // and its width into --radix-collapsible-content-width
    await the(
      Boolean(content.style.getPropertyValue('--radix-collapsible-content-width')),
    ).should.be.true()
    await wait(40)

    // A native click, which runs at once: the harness's (test-helpers') would also wait for
    // the exit animation, and this looks while it runs.
    details.trigger.click()
    await rerender()
    // the trigger says closed at once
    await details.read('isOpen').should.be.false()
    // while the content animates out
    await details.read('isShown').should.be.true()
    // with its content
    await the(content.textContent!.trim()).should.equal('The details.')
    // measured again as it closes, for the animation
    await the(height()).should.equal('40px')

    await settled()
    // hidden once the animation ends
    await details.read('isShown').should.be.false()
    await details.attributeOf(content, 'hidden').should.not.be.null()
    await details.textOf(content).should.equal('')
    await a11yAudit()
  })

  test('content open from the start neither animates in nor is measured until it changes', async function () {
    await render(
      <template>
        <style>
          @keyframes test-grow {
            from {
              height: 0;
            }
            to {
              height: 40px;
            }
          }
          .growing[data-state="open"] {
            animation: test-grow 150ms;
          }
        </style>
        <Collapsible @defaultOpen={{true}} as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content class="growing"><div style="height: 40px">The details.</div></c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    const content = details.content!
    await details.read('isShown').should.be.true()
    // its animation is held off
    await the(content.style.animationName).should.equal('none')
    // so nothing animates in
    await the(content.getAnimations()).should.have.length(0)
    // and it is not measured yet, as in Radix
    await the(content.style.getPropertyValue('--radix-collapsible-content-height')).should.equal('')

    await new Promise(resolve => requestAnimationFrame(resolve))
    await details.close()
    // closing, after the first frame, measures it
    await the(content.style.getPropertyValue('--radix-collapsible-content-height')).should.equal(
      '40px',
    )
    // and gives its animation back
    await the(content.style.animationName).should.equal('')
    await a11yAudit()
  })

  test('@forceMount keeps the content rendered and shown, for animating it yourself', async function () {
    await render(
      <template>
        <Collapsible as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content @forceMount={{true}}>Always here.</c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    await details.read('isOpen').should.be.false()
    await details.attributeOf('content', 'hidden').should.be.null()
    await details.textOf('content').should.equal('Always here.')
    // its data-state still follows
    await details.attributeOf('content', 'data-state').should.equal('closed')
    await details.toggle()
    await details.attributeOf('content', 'data-state').should.equal('open')
    await a11yAudit()
  })

  test('RTL: it works the same inside a right-to-left provider', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Collapsible as |c|>
            <c.Trigger>تفاصيل</c.Trigger>
            <c.Content>التفاصيل.</c.Content>
          </Collapsible>
        </DirectionProvider>
      </template>,
    )
    const details = new CollapsibleHarness()
    await details.styleOf('element', 'direction').should.equal('rtl')
    await details.open()
    await details.read('text').should.equal('التفاصيل.')
    await a11yAudit()
  })

  test('the yield gives isOpen and toggle, and nested collapsibles are each their own', async function () {
    await render(
      <template>
        <Collapsible @name="outer" as |outer|>
          <outer.Trigger>Outer {{if outer.isOpen "open" "closed"}}</outer.Trigger>
          <button
            id="toggle"
            type="button"
            data-test-toggle
            {{on "click" outer.toggle}}
          >Toggle</button>
          <outer.Content>
            <Collapsible @name="inner" as |inner|>
              <inner.Trigger>Inner</inner.Trigger>
              <inner.Content>Deep.</inner.Content>
            </Collapsible>
          </outer.Content>
        </Collapsible>
      </template>,
    )
    const outer = new CollapsibleHarness('outer')
    await outer.read('label').should.equal('Outer closed')
    await fixture('toggle').locate().click()
    await outer.read('label').should.equal('Outer open')

    const inner = outer.find(CollapsibleHarness, 'inner')
    await inner.read('isOpen').should.be.false()
    await inner.open()
    await inner.read('text').should.equal('Deep.')
    // its own trigger
    await the(outer.trigger.textContent!.trim()).should.equal('Outer open')
    await a11yAudit()
  })
})
