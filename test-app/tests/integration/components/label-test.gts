/* eslint-disable ember/template-no-pointer-down-event-binding, ember/template-no-invalid-interactive -- The tests record each press. */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, rerender } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Label, asLabel, labelAttributes, labelClasses } from '@ember-joinery/ember'
import { LabelHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { PressedLabel } from 'test-app/tests/helpers/harnesses/components/label'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | components | label', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a native label with upstream classes and data attributes', async function () {
    await render(
      <template>
        <Label @name="email" for="email">Your email address</Label>
        <input id="email" type="email" data-test-email />
      </template>,
    )
    const email = new LabelHarness('email')
    await email.tagNameOf().should.equal('label')
    await email.classesOf().should.include('jn-label')
    await email.attributeOf('element', 'data-slot').should.equal('label')
    await email.attributeOf('element', 'data-test-jn').should.equal('label')
    await email.attributeOf('element', 'data-test-jn-name').should.equal('email')
    await email.attributeOf('element', 'for').should.equal('email')
    await email.read('text').should.equal('Your email address')
    await email.read('control').should.equal(fixture('email').element)
    await a11yAudit()
  })

  test('its style sheet sets it in a small, medium line, without Tailwind', async function () {
    await render(
      <template>
        <Label @name="terms" for="terms"><span>✓</span> Accept terms</Label>
        <input id="terms" type="checkbox" />
      </template>,
    )
    const terms = new LabelHarness('terms')
    await terms.styleOf('element', 'display').should.equal('flex')
    await terms.styleOf('element', 'align-items').should.equal('center')
    // gap-2
    await terms.styleOf('element', 'column-gap').should.equal('8px')
    // text-sm
    await terms.styleOf('element', 'font-size').should.equal('14px')
    // leading-none
    await terms.styleOf('element', 'line-height').should.equal('14px')
    // font-medium
    await terms.styleOf('element', 'font-weight').should.equal('500')
    // select-none
    await terms.styleOf('element', 'user-select').should.equal('none')
    await terms.styleOf('element', 'opacity').should.equal('1')
    await a11yAudit()
  })

  test('it dims beside a disabled peer, and inside a disabled group', async function () {
    await render(
      <template>
        <div>
          <input id="off" type="checkbox" class="peer" disabled />
          <Label @name="peer" for="off">Disabled peer</Label>
        </div>
        <div>
          <input id="on" type="checkbox" class="peer" />
          <Label @name="enabled" for="on">Enabled peer</Label>
        </div>
        <div class="group" data-disabled="true">
          <Label @name="group" for="grouped">In a disabled group</Label>
          <input id="grouped" type="checkbox" disabled />
        </div>
      </template>,
    )
    const peer = new LabelHarness('peer')
    await peer.read('isControlDisabled').should.be.true()
    // peer-disabled:opacity-50
    await peer.styleOf('element', 'opacity').should.equal('0.5')
    // peer-disabled:cursor-not-allowed
    await peer.styleOf('element', 'cursor').should.equal('not-allowed')
    await new LabelHarness('enabled').styleOf('element', 'opacity').should.equal('1')
    const group = new LabelHarness('group')
    // group-data-[disabled=true]:opacity-50
    await group.styleOf('element', 'opacity').should.equal('0.5')
    // group-data-[disabled=true]:pointer-events-none
    await group.styleOf('element', 'pointer-events').should.equal('none')
    await a11yAudit()
  })

  test('a click focuses or toggles its control, and a double click selects no text', async function () {
    const prevented: boolean[] = []
    const record = (event: MouseEvent) => prevented.push(event.defaultPrevented)
    await render(
      <template>
        <div {{on "mousedown" record}}>
          <input id="accept" type="checkbox" data-test-accept />
          <Label @name="accept" for="accept">Accept terms and conditions</Label>
          <Label @name="name" for="name">Name</Label>
          <input id="name" data-test-name />
        </div>
      </template>,
    )
    const accept = new PressedLabel('accept')
    await accept.click()
    await the(await fixture('accept').locate().isChecked()).should.be.true()
    await accept.click()
    await the(await fixture('accept').locate().isChecked()).should.be.false()
    await new LabelHarness('name').click()
    await fixture('name').isFocusedAt().should.be.true()

    prevented.length = 0
    await accept.press(2)
    // the second press of a double click selects no text
    await the(prevented).should.eql([true])
    await a11yAudit()
  })

  test('@as and the asLabel modifier render the same classes and attributes', async function () {
    const prevented: boolean[] = []
    const record = (event: MouseEvent) => prevented.push(event.defaultPrevented)
    await render(
      <template>
        <div {{on "mousedown" record}}>
          <Label @name="x" data-case="component">Volume</Label>
          <label data-case="modifier" {{asLabel name="x"}}>Volume</label>
          <Label @as="span" @name="span" id="volume">Volume</Label>
          <span id="by-modifier" {{asLabel name="modified"}}>Volume</span>
          <div role="slider" aria-labelledby="volume" aria-valuenow="5" tabindex="0"></div>
          <div role="slider" aria-labelledby="by-modifier" aria-valuenow="5" tabindex="0"></div>
        </div>
      </template>,
    )
    // the component and the modifier both render a label named "x", in this order
    const component = new LabelHarness({ name: 'x', index: 0 })
    const modified = new LabelHarness({ name: 'x', index: 1 })
    await component.attributeOf('element', 'data-case').should.equal('component')
    await modified.attributeOf('element', 'data-case').should.equal('modifier')
    await the(rendering(component.element)).should.eql(rendering(modified.element))
    await the(rendering(component.element).classes).should.eql(labelClasses().split(' ').sort())
    for (const [name, value] of Object.entries(labelAttributes({ name: 'x' }))) {
      // the attribute of the component is the one labelAttributes gives
      await component.attributeOf('element', name).should.equal(value ?? null)
    }
    const asSpan = new LabelHarness('span')
    await asSpan.tagNameOf().should.equal('span')
    await asSpan.classesOf().should.include('jn-label')
    const byModifier = new PressedLabel('modified')
    // styled as a label
    await byModifier.styleOf('element', 'font-size').should.equal('14px')
    await byModifier.press(2)
    // with the primitive’s double-click behaviour
    await the(prevented).should.eql([true])
    await rerender()
    await a11yAudit()
  })

  test('RTL: it lays out from the right, beside its control', async function () {
    await render(
      <template>
        <div class="row" style="display: flex; gap: 8px">
          <input id="ltr" type="checkbox" />
          <Label @name="ltr" for="ltr">Accept terms and conditions</Label>
        </div>
        <DirectionProvider @dir="rtl">
          <div style="display: flex; gap: 8px">
            <input id="rtl" type="checkbox" />
            <Label @name="rtl" for="rtl">قبول الشروط والأحكام</Label>
          </div>
        </DirectionProvider>
      </template>,
    )
    const ltr = new LabelHarness('ltr')
    const rtl = new LabelHarness('rtl')
    // left to right, the label follows its checkbox on the right
    await the((await ltr.boxOf()).left).should.be.above((await ltr.boxOf(ltr.control)).left)
    // right to left, it is on the left
    await the((await rtl.boxOf()).right).should.be.below((await rtl.boxOf(rtl.control)).left)
    await rtl.styleOf('element', 'direction').should.equal('rtl')
    await a11yAudit()
  })
})
