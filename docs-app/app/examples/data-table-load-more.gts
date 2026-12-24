import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { modifier } from 'ember-modifier'
import { viewport } from '@ember-joinery/primitives/viewport'
import { DataTable, tableFeatures } from '@ember-joinery/data-table'

type Payment = {
  id: string
  email: string
  amount: number
}

const PAGE_SIZE = 20
const TOTAL = 60

// A stand-in for an API that gives one page of payments at a time.
function paymentsPage(page: number): Payment[] {
  return Array.from({ length: PAGE_SIZE }, (_, index) => {
    const number = page * PAGE_SIZE + index + 1
    return {
      id: `PAY-${String(number).padStart(3, '0')}`,
      email: `customer${number}@example.com`,
      amount: 40 + ((number * 37) % 900),
    }
  })
}

const usd = (amount: number) =>
  new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format(amount)

// No pagination: the table shows every row of @data.
const features = tableFeatures({})

// A sentinel in <:bodyEnd> loads the next page when it scrolls into view. The new rows push it
// down, out of view, until the user scrolls to the end again.
export default class DataTableLoadMore extends Component {
  @tracked payments: Payment[] = paymentsPage(0)

  get done(): boolean {
    return this.payments.length >= TOTAL
  }

  loadNextPage = () => {
    if (this.done) return
    this.payments = [...this.payments, ...paymentsPage(this.payments.length / PAGE_SIZE)]
  }

  sentinel = modifier((element: Element) => {
    const observers = viewport(this)
    const onChange = (entry: IntersectionObserverEntry) => {
      if (entry.isIntersecting) this.loadNextPage()
    }
    observers.observe(element, onChange)
    return () => observers.unobserve(element, onChange)
  })

  <template>
    <div
      class="h-80 w-full overflow-auto rounded-md border"
      role="region"
      tabindex="0"
      aria-label="Payments"
    >
      <DataTable @data={{this.payments}} @features={{features}} @name="payments">
        <:columns as |t|>
          <t.Column @id="id" @label="Payment" />
          <t.Column @id="email" @label="Email" />
          <t.Column @id="amount" @label="Amount" @format={{usd}} @align="end" />
        </:columns>
        <:bodyEnd>
          {{#if this.done}}
            <p class="p-4 text-center text-sm text-muted-foreground">No more payments.</p>
          {{else}}
            <p class="p-4 text-center text-sm text-muted-foreground" {{this.sentinel}}>
              Loading more payments…
            </p>
          {{/if}}
        </:bodyEnd>
      </DataTable>
    </div>
  </template>
}
