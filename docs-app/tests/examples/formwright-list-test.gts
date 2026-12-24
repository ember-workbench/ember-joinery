import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field, list, type ListHarness } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { CardHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { InputFieldHarness, NumberFieldHarness, form } from '@ember-joinery/formwright/test-support'
import FormwrightList from 'docs-app/examples/formwright-list'

class LineItemForm extends FormHarness {
  @field(InputFieldHarness) declare description: InputFieldHarness
  @field(NumberFieldHarness) declare quantity: NumberFieldHarness
}

class InvoiceForm extends FormHarness {
  static override formName = 'invoice'
  @list(LineItemForm) declare items: ListHarness<LineItemForm>
}

class Invoice extends CardHarness {
  @form(InvoiceForm) declare invoice: InvoiceForm
}

const box = (element: Element) => element.getBoundingClientRect()
const middle = (element: Element) => box(element).top + box(element).height / 2

module('Example | formwright-list', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('line items are added, checked, moved and removed', async function (assert) {
    await render(
      <template>
        <FormwrightList />
        <Toaster />
      </template>,
    )
    const { invoice } = new Invoice()
    const { items } = invoice
    await items.read('length').should.equal(2)
    await the(items.item(0).description.value).should.equal('Design')

    const first = items.item(0)
    const row = [...first.element.querySelectorAll('.fw-list-button')]
    assert.deepEqual(
      row.map(button => button.getAttribute('aria-label')),
      ['Move item 1 up', 'Move item 1 down', 'Remove item 1'],
    )
    for (const button of row) {
      assert.true(
        Math.abs(middle(button) - middle(first.description.control)) <= 1,
        `${button.getAttribute('aria-label')} is in line with the input`,
      )
    }
    await a11yAudit()

    await items.add()
    await items.read('length').should.equal(3)
    await invoice.submit()
    await the(items.item(2).description.errors).should.eql(['Enter a description.'])
    await a11yAudit()

    await items.item(2).description.fillIn('Hosting')
    await items.item(2).quantity.fillIn(12)
    await items.move(2, 0)
    await items.remove(2)
    await invoice.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      items: [
        { description: 'Hosting', quantity: 12 },
        { description: 'Design', quantity: 1 },
      ],
    })
  })

  test('the last item cannot be removed', async function () {
    await render(<template><FormwrightList /></template>)
    const { items } = new Invoice().invoice
    await items.remove(1)
    await items.read('length').should.equal(1)
    await the(
      items.item(0).element.querySelector<HTMLButtonElement>('[data-test-fw-list-remove]')!
        .disabled,
    ).should.be.true()
    await a11yAudit()
  })
})
