import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChevronsUpDown } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Collapsible, FieldGroup, Icon } from '@ember-joinery/ember'
import { ButtonHarness, CollapsibleHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | components | collapsible', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's slots, and no styles of its own", async function () {
    await render(
      <template>
        <Collapsible @name="faq" as |c|>
          <c.Trigger>Can I use this in my project?</c.Trigger>
          <c.Content>Yes. Free to use for personal and commercial projects.</c.Content>
        </Collapsible>
      </template>,
    )
    const faq = new CollapsibleHarness('faq')
    await faq.attributeOf('element', 'data-slot').should.equal('collapsible')
    await faq.attributeOf('element', 'data-state').should.equal('closed')
    await faq.tagNameOf('trigger').should.equal('button')
    await faq.attributeOf('trigger', 'data-slot').should.equal('collapsible-trigger')
    await faq.attributeOf('trigger', 'type').should.equal('button')
    await faq.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await faq.attributeOf('content', 'data-slot').should.equal('collapsible-content')
    await faq.attributeOf('content', 'hidden').should.not.be.null()
    await faq.read('controlsContent').should.be.true()
    // Before 7.1, Ember gives the root `ember-view` too; rendering() leaves that out.
    // upstream gives it no classes
    await the(rendering(faq.element).classes).should.eql([])

    await faq.open()
    await faq.read('text').should.equal('Yes. Free to use for personal and commercial projects.')
    await faq.attributeOf('element', 'data-state').should.equal('open')
    const styles = getComputedStyle(faq.content!)
    await the(styles.display).should.equal('block')
    // it adds no spacing: the caller's classes lay it out
    await the(styles.paddingTop).should.equal('0px')
    await a11yAudit()
  })

  test('closed content stays hidden whatever display it is given, as under preflight', async function () {
    // Upstream's examples lay the content out with classes (`flex`, `p-2.5`), which Tailwind's
    // preflight keeps from showing a `hidden` element; Joinery's base does the same for its parts.
    await render(
      <template>
        <Collapsible @name="details" as |c|>
          <c.Trigger>Product details</c.Trigger>
          <c.Content style="display: flex; padding: 10px">More about it.</c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness('details')
    await details.attributeOf('content', 'hidden').should.not.be.null()
    await details.styleOf('content', 'display').should.equal('none')
    // it takes no space
    await the(details.content!.offsetHeight).should.equal(0)
    await details.read('isShown').should.be.false()

    await details.open()
    await details.read('isShown').should.be.true()
    // the given display
    await details.styleOf('content', 'display').should.equal('flex')

    await details.close()
    // hidden again
    await details.read('isShown').should.be.false()
    await a11yAudit()
  })

  test('a Button becomes the trigger with the yielded modifier, as upstream asChild', async function () {
    await render(
      <template>
        <form>
          <Collapsible @name="order" as |c|>
            <h4>Order #4189</h4>
            <Button @variant="ghost" @size="icon" @name="toggle" {{c.trigger}}>
              <Icon @icon={{ChevronsUpDown}} />
              <span class="sr-only">Toggle details</span>
            </Button>
            <c.Content>
              <p>Shipping address</p>
            </c.Content>
          </Collapsible>
        </form>
      </template>,
    )
    const order = new CollapsibleHarness('order')
    const toggle = new ButtonHarness('toggle')
    // the Button is the trigger
    await order.read('trigger').should.equal(toggle.element)
    // and still a ghost button
    await toggle.read('variant').should.equal('ghost')
    await toggle.classesOf().should.include('jn-button')
    // upstream's Slot puts its data-slot on it
    await toggle.attributeOf('element', 'data-slot').should.equal('collapsible-trigger')
    // so it never submits the form
    await toggle.attributeOf('element', 'type').should.equal('button')
    await toggle.attributeOf('element', 'aria-expanded').should.equal('false')
    await toggle.read('label').should.equal('Toggle details')

    await toggle.click()
    await order.read('isOpen').should.be.true()
    await order.read('text').should.equal('Shipping address')
    await toggle.attributeOf('element', 'data-state').should.equal('open')
    await a11yAudit()
  })

  test('controlled and uncontrolled, and disabled', async function () {
    class State {
      @tracked open = false
      setOpen = (open: boolean) => (this.open = open)
    }
    const state = new State()
    await render(
      <template>
        <Collapsible @open={{state.open}} @onOpenChange={{state.setOpen}} @name="controlled" as |c|>
          <c.Trigger>Controlled</c.Trigger>
          <c.Content>Controlled content.</c.Content>
        </Collapsible>
        <Collapsible @defaultOpen={{true}} @name="uncontrolled" as |c|>
          <c.Trigger>Uncontrolled</c.Trigger>
          <c.Content>Uncontrolled content.</c.Content>
        </Collapsible>
        <Collapsible @disabled={{true}} @name="disabled" as |c|>
          <c.Trigger>Disabled</c.Trigger>
          <c.Content>Disabled content.</c.Content>
        </Collapsible>
      </template>,
    )
    const controlled = new CollapsibleHarness('controlled')
    await controlled.open()
    // @onOpenChange heard it
    await the(state.open).should.be.true()
    await controlled.read('isOpen').should.be.true()
    state.open = false
    await settled()
    // it follows @open
    await controlled.read('isOpen').should.be.false()

    const uncontrolled = new CollapsibleHarness('uncontrolled')
    // @defaultOpen
    await uncontrolled.read('isOpen').should.be.true()
    await uncontrolled.close()
    await uncontrolled.read('isShown').should.be.false()

    const disabled = new CollapsibleHarness('disabled')
    await disabled.read('isDisabled').should.be.true()
    await disabled.attributeOf('element', 'data-disabled').should.equal('')
    await disabled.toggle().catch(() => undefined)
    await disabled.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('keyboard: Tab reaches the trigger, and the open content after it', async function () {
    await render(
      <template>
        <button id="before" type="button" data-test-before>Before</button>
        <Collapsible @defaultOpen={{true}} as |c|>
          <c.Trigger>Details</c.Trigger>
          <c.Content><a href="#more" data-test-more>More details</a></c.Content>
        </Collapsible>
      </template>,
    )
    const details = new CollapsibleHarness()
    await fixture('before').locate().focus()
    await tab()
    await details.isFocusedAt('trigger').should.be.true()
    await tab()
    await fixture('more').isFocusedAt().should.be.true()
    await details.close()
    // closing moves focus nowhere else
    await details.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('the harness finds content inside another component through aria-controls', async function () {
    // Upstream's settings panel puts its CollapsibleContent inside a FieldGroup, whose root is
    // the content's nearest component root, so the part lookup alone can't reach it.
    await render(
      <template>
        <Collapsible @name="settings" as |c|>
          <FieldGroup>
            <c.Content>Two more radii</c.Content>
          </FieldGroup>
          <c.Trigger>More</c.Trigger>
        </Collapsible>
      </template>,
    )
    const settings = new CollapsibleHarness('settings')
    await settings.attributeOf('content', 'data-slot').should.equal('collapsible-content')
    await settings.read('controlsContent').should.be.true()
    await settings.read('isShown').should.be.false()
    await settings.read('text').should.equal('')

    await settings.open()
    await settings.read('isShown').should.be.true()
    await settings.read('text').should.equal('Two more radii')
    await a11yAudit()
  })

  test('RTL: it lays out right to left inside a provider', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Collapsible class="flex" as |c|>
            <span id="title">الطلب #4189</span>
            <c.Trigger id="trigger">تبديل</c.Trigger>
            <c.Content>عنوان الشحن</c.Content>
          </Collapsible>
        </DirectionProvider>
      </template>,
    )
    const details = new CollapsibleHarness()
    const title = document.getElementById('title')!.getBoundingClientRect()
    const trigger = details.trigger.getBoundingClientRect()
    // the second item sits to the left of the first
    await the(Boolean(trigger.left < title.left)).should.be.true()
    await details.open()
    await details.read('text').should.equal('عنوان الشحن')
    await a11yAudit()
  })
})
