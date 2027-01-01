/* eslint-disable ember/template-no-pointer-down-event-binding, ember/template-no-invalid-interactive, ember/template-no-nested-interactive, ember/template-require-input-label -- The tests record each press. Label is a <label>. */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Label, preventLabelSelection } from '@ember-joinery/primitives/label'
import { LabelHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Presser } from 'test-app/tests/helpers/harnesses/primitives/label'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** Presses `element` with a click count of `detail`. */
const press = (element: Element, detail: number) => new Presser().press(element, detail)

/** Records, after the label's own listeners, whether a `mousedown` was prevented. */
function recorder() {
  const prevented: boolean[] = []
  return {
    prevented,
    record: (event: MouseEvent) => prevented.push(event.defaultPrevented),
  }
}

module('Integration | primitives | label', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a native label that names its control and passes it a click', async function () {
    await render(
      <template>
        <Label @name="email" for="email" class="mine">Your email address</Label>
        <input id="email" type="email" data-test-email />
        <Label @name="wrapped"><input type="checkbox" data-test-remember /> Remember me</Label>
      </template>,
    )
    const email = new LabelHarness('email')
    await email.tagNameOf().should.equal('label')
    await email.classesOf().should.include('mine')
    await email.attributeOf('element', 'for').should.equal('email')
    // no styles, so no slot
    await email.attributeOf('element', 'data-slot').should.be.null()
    await email.read('text').should.equal('Your email address')
    await email.read('control').should.equal(fixture('email').element)
    await email.click()
    // a click on the label focuses its input
    await fixture('email').isFocusedAt().should.be.true()

    const wrapped = new LabelHarness('wrapped')
    await wrapped.read('control').should.equal(fixture('remember').element)
    await wrapped.click()
    // a click on the label toggles its checkbox
    await the(await fixture('remember').locate().isChecked()).should.be.true()
    await a11yAudit()
  })

  test("a double click doesn't select its text, but a control inside it is left alone", async function () {
    const { prevented, record } = recorder()
    await render(
      <template>
        {{! The listener is on an ancestor, so it hears the event after the label's own. }}
        <div {{on "mousedown" record}}>
          <Label @name="terms"><input type="checkbox" /> Accept terms</Label>
        </div>
      </template>,
    )
    const terms = new LabelHarness('terms')
    await press(terms.element, 1)
    await press(terms.element, 2)
    await press(terms.control!, 2)
    // a single press is left alone, a double on the text is prevented, one on the input is not
    await the(prevented).should.eql([false, true, false])
    await a11yAudit()
  })

  test("your own mousedown listener runs before the label's", async function () {
    const { prevented, record } = recorder()
    const order: string[] = []
    const mine = (event: MouseEvent) => order.push(`mine:${event.defaultPrevented}`)
    await render(
      <template>
        <div {{on "mousedown" record}}>
          <Label @name="name" for="name" {{on "mousedown" mine}}>Name</Label>
          <input id="name" />
        </div>
      </template>,
    )
    const name = new LabelHarness('name')
    await press(name.element, 2)
    // the caller's listener ran before the label's
    await the(order).should.eql(['mine:false'])
    // then the label prevented the selection
    await the(prevented).should.eql([true])
    await a11yAudit()
  })

  test('@as renders another tag, and preventLabelSelection works on its own', async function () {
    const { prevented, record } = recorder()
    await render(
      <template>
        <div {{on "mousedown" record}}>
          <Label @as="span" @name="volume" id="volume-label">Volume</Label>
          <div role="slider" aria-labelledby="volume-label" aria-valuenow="5" tabindex="0"></div>
          <span id="plain" data-test-plain {{on "mousedown" preventLabelSelection}}>Plain</span>
        </div>
      </template>,
    )
    const volume = new LabelHarness('volume')
    await volume.tagNameOf().should.equal('span')
    // only a <label> has a control of its own
    await volume.read('control').should.be.null()
    await volume.read('isControlDisabled').should.be.false()
    await press(volume.element, 2)
    await press(fixture('plain').element, 3)
    await the(prevented).should.eql([true, true])
    await a11yAudit()
  })

  test('the harness reads whether its control is disabled', async function (assert) {
    await render(
      <template>
        <Label @name="off" for="off">Off</Label>
        <input id="off" disabled />
        <Label @name="on" for="on">On</Label>
        <input id="on" />
        <Label @name="none">Nothing</Label>
      </template>,
    )
    await new LabelHarness('off').read('isControlDisabled').should.be.true()
    await new LabelHarness('on').read('isControlDisabled').should.be.false()
    await new LabelHarness('none').read('isControlDisabled').should.be.false()
    await new LabelHarness('none').read('control').should.be.null()
    assert.throws(() => new LabelHarness('missing').element, /no label "missing" found/)
    await a11yAudit()
  })
})
