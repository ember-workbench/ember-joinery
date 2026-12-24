import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Form, type ErrorMap } from '@ember-formwright/ember'
import { FormHarness, field, list, type ListHarness } from '@ember-formwright/test-support'
import { Button, FieldLegend, FieldSet, Icon, asButton } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import {
  CheckboxFieldHarness,
  InputFieldHarness,
  NumberFieldHarness,
} from '@ember-joinery/formwright/test-support'
import { ArrowDown, ArrowUp, Trash2 } from 'lucide'

class Line {
  @tracked sku = ''
  @tracked quantity: number | null = 1
  @tracked taxable = false
}

const line = (sku: string, quantity: number) => Object.assign(new Line(), { sku, quantity })

class Order {
  @tracked lines: Line[] = [line('OAK', 2), line('ASH', 1)]
}

const newLine = () => new Line()

const rules = (order: Order): ErrorMap<Order> => {
  const errors: Record<string, string[]> = {}
  order.lines.forEach((item, i) => {
    if (!item.sku) errors[`lines.${i}.sku`] = ['Enter a SKU.']
  })
  return errors as ErrorMap<Order>
}

class LineForm extends FormHarness {
  @field(InputFieldHarness) declare sku: InputFieldHarness
  @field(NumberFieldHarness) declare quantity: NumberFieldHarness
  @field(CheckboxFieldHarness) declare taxable: CheckboxFieldHarness
}

class OrderForm extends FormHarness {
  static override formName = 'order'
  @list(LineForm) declare lines: ListHarness<LineForm>
}

const box = (element: Element) => element.getBoundingClientRect()
const middle = (element: Element) => box(element).top + box(element).height / 2
const inLine = (a: Element, b: Element) => Math.abs(middle(a) - middle(b)) <= 1

/** The buttons of the item at `index`, in order. */
const buttons = (form: OrderForm, index: number) => [
  ...form.lines.item(index).element.querySelectorAll<HTMLElement>(':scope > .fw-list-button'),
]

const LOOK = [
  'height',
  'paddingInlineStart',
  'borderTopWidth',
  'borderTopColor',
  'borderTopLeftRadius',
  'backgroundColor',
  'fontSize',
  'fontWeight',
] as const

module('Integration | formwright | list', function (hooks) {
  setupRenderingTest(hooks)

  hooks.before(function () {
    setupJoineryForms()
  })

  test('each item is a row of Fields, its buttons in line with the controls', async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 40rem">
          <Form @model={{model}} @name="order" @validator={{rules}} as |f|>
            <f.List @for="lines" @add={{newLine}} @legend="Line items" as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="SKU" />
                <item.Field @for="quantity" @control="number" @label="Quantity" />
                <item.MoveUp {{asButton variant="ghost" size="icon"}}>
                  <Icon @icon={{ArrowUp}} />
                </item.MoveUp>
                <item.MoveDown {{asButton variant="ghost" size="icon"}}>
                  <Icon @icon={{ArrowDown}} />
                </item.MoveDown>
                <item.Remove {{asButton variant="ghost" size="icon"}}>
                  <Icon @icon={{Trash2}} />
                </item.Remove>
              </l.Item>
              <l.Add {{asButton variant="outline" size="sm"}}>Add line item</l.Add>
            </f.List>
            <f.Submit {{asButton}}>Save</f.Submit>
          </Form>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const first = form.lines.item(0)

    for (const element of [form.lines.element, first.element]) {
      const style = getComputedStyle(element)
      assert.strictEqual(style.borderTopWidth, '0px', `${element.className}: no border`)
      assert.strictEqual(style.paddingTop, '0px', `${element.className}: no padding`)
      assert.strictEqual(style.minWidth, '0px', `${element.className}: can shrink`)
    }

    const aligned = (index: number, message: string) => {
      const item = form.lines.item(index)
      const row = buttons(form, index)
      assert.strictEqual(row.length, 3)
      for (const button of row) {
        assert.true(
          inLine(button, item.sku.control),
          `${message}: ${button.getAttribute('aria-label')} is in line with the control`,
        )
      }
      assert.true(inLine(item.quantity.control, item.sku.control), `${message}: the controls`)
      assert.true(box(row.at(-1)!).right <= box(item.element).right + 1, `${message}: no overflow`)
      assert.true(
        box(item.quantity.control).right <= box(row[0]!).left,
        `${message}: the buttons come after the fields, on the same line`,
      )
      assert.true(
        box(item.sku.control).width > box(row[0]!).width * 3,
        `${message}: the fields take the free width`,
      )
    }
    aligned(0, 'valid')

    const firstTop = box(first.element).top
    const secondTop = box(form.lines.item(1).element).top
    await first.sku.fillIn('')
    await form.submit()
    assert.deepEqual(first.sku.errors, ['Enter a SKU.'])
    aligned(0, 'with an error under the field')
    aligned(1, 'the next item')
    assert.true(
      box(form.lines.item(1).element).top - box(first.element).top > secondTop - firstTop,
      'the error pushes the next item down',
    )

    await first.sku.fillIn('ELM')
    await form.lines.add()
    await form.lines.read('length').should.equal(3)
    await form.lines.item(2).sku.fillIn('PINE')
    await form.lines.move(2, 0)
    assert.deepEqual(
      model.lines.map(item => item.sku),
      ['PINE', 'ELM', 'ASH'],
    )
    await form.lines.remove(1)
    assert.deepEqual(
      model.lines.map(item => item.sku),
      ['PINE', 'ASH'],
    )
    await a11yAudit()
  })

  test('the list and its legend look like a FieldSet and its FieldLegend', async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 40rem">
          <Form @model={{model}} @name="order" as |f|>
            <f.List @for="lines" @add={{newLine}} @legend="Line items" as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="SKU" />
              </l.Item>
              <l.Add />
            </f.List>
          </Form>
          <FieldSet data-test-reference>
            <FieldLegend>Line items</FieldLegend>
          </FieldSet>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const fieldSet = document.querySelector('[data-test-reference]')!
    const legend = form.lines.element.querySelector(':scope > .fw-legend')!
    const reference = fieldSet.querySelector('legend')!
    for (const property of ['fontSize', 'fontWeight', 'marginBottom', 'textTransform'] as const) {
      assert.strictEqual(
        getComputedStyle(legend)[property],
        getComputedStyle(reference)[property],
        `legend: ${property}`,
      )
    }
    assert.strictEqual(
      getComputedStyle(form.lines.element).rowGap,
      getComputedStyle(fieldSet).rowGap,
      "the list's gap",
    )
    const [, second] = [form.lines.item(0).element, form.lines.item(1).element]
    assert.true(box(second!).top > box(form.lines.item(0).element).bottom, 'items stack')
    const add = form.lines.element.querySelector('.fw-list-add')!
    assert.true(box(add).width < box(form.lines.element).width / 2, 'add is as wide as its text')
  })

  test("without asButton, the buttons look like Joinery's outline Button and line up", async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 40rem">
          <Form @model={{model}} @name="order" as |f|>
            <f.List @for="lines" @add={{newLine}} as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="SKU" />
                <item.MoveUp />
                <item.MoveDown />
                <item.Remove />
              </l.Item>
              <l.Add />
            </f.List>
          </Form>
          <Button @variant="outline" data-test-reference>Remove</Button>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const reference = getComputedStyle(document.querySelector('[data-test-reference]')!)
    const row = buttons(form, 0)
    const add = form.lines.element.querySelector<HTMLElement>('.fw-list-add')!
    for (const button of [...row, add]) {
      const style = getComputedStyle(button)
      for (const property of LOOK) {
        assert.strictEqual(style[property], reference[property], `${button.className}: ${property}`)
      }
    }
    for (const button of row) {
      assert.true(inLine(button, form.lines.item(0).sku.control), `${button.className}: in line`)
    }
    const [up, down, remove] = row
    assert.true(
      box(up!).top === box(remove!).top && box(down!).top === box(remove!).top,
      'one line',
    )
    assert.true(box(remove!).right <= box(form.lines.item(0).element).right + 1, 'no overflow')
    await a11yAudit()
  })

  test('in a narrow list, the Fields stack and the buttons go under them', async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 15rem">
          <Form @model={{model}} @name="order" as |f|>
            <f.List @for="lines" @add={{newLine}} as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="Description" />
                <item.Field @for="quantity" @control="number" @label="Quantity" />
                <item.MoveUp {{asButton variant="ghost" size="icon"}}>
                  <Icon @icon={{ArrowUp}} />
                </item.MoveUp>
                <item.Remove {{asButton variant="ghost" size="icon"}}>
                  <Icon @icon={{Trash2}} />
                </item.Remove>
              </l.Item>
            </f.List>
          </Form>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const item = form.lines.item(0)
    const [up, remove] = buttons(form, 0)
    const width = box(item.element).width
    for (const control of [item.sku.control, item.quantity.control]) {
      assert.true(Math.abs(box(control).width - width) <= 1, 'a control takes the full width')
    }
    assert.true(box(item.sku.control).bottom < box(item.quantity.control).top, 'the Fields stack')
    assert.true(box(item.quantity.control).bottom < box(up!).top, 'the buttons come after')
    assert.true(box(up!).top === box(remove!).top, 'the buttons, on one line')
    assert.true(box(remove!).right <= box(item.element).right + 1, 'no overflow')
  })

  test('a checkbox Field keeps its label beside it, in line with the controls', async function (assert) {
    const model = new Order()
    await render(
      <template>
        <div style="width: 40rem">
          <Form @model={{model}} @name="order" as |f|>
            <f.List @for="lines" @add={{newLine}} as |l|>
              <l.Item as |item|>
                <item.Field @for="sku" @label="SKU" />
                <item.Field @for="taxable" @control="checkbox" @label="Taxable" />
                <item.Remove {{asButton variant="ghost" size="icon"}}>
                  <Icon @icon={{Trash2}} />
                </item.Remove>
              </l.Item>
            </f.List>
          </Form>
        </div>
      </template>,
    )
    const form = new OrderForm()
    const item = form.lines.item(0)
    const checkbox = item.taxable.checkbox.element
    const label = item.taxable.element.querySelector('label')!
    assert.true(inLine(checkbox, item.sku.control), 'the checkbox is in line with the input')
    assert.true(inLine(label, checkbox), 'its label is beside it')
    assert.true(box(label).left > box(checkbox).right, 'after it')
    const [remove] = buttons(form, 0)
    assert.true(inLine(remove!, item.sku.control), 'the button is in line')
    await item.taxable.check()
    assert.true(model.lines[0]!.taxable)
    await a11yAudit()
  })
})
