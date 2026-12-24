import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Badge, Button, Table } from '@ember-joinery/ember'
import type { Invoice } from './data.ts'

const variant = (status: string) =>
  status === 'Overdue' ? 'default' : status === 'Paid' ? 'secondary' : 'outline'
const is = (invoice: Invoice, selected: Invoice) => invoice === selected

/**
 * The Invoices screen: a table. The button in each row selects its invoice, which the shell's
 * aside then shows.
 */
const InvoicesScreen: TOC<{
  Args: { invoices: Invoice[]; selected: Invoice; onSelect: (invoice: Invoice) => void }
}> = <template>
  <Table aria-label="Invoices" as |t|>
    <t.Header>
      <t.Row>
        <t.Head>Invoice</t.Head>
        <t.Head>Customer</t.Head>
        <t.Head>Status</t.Head>
        <t.Head>Due</t.Head>
        <t.Head class="text-end">Amount</t.Head>
      </t.Row>
    </t.Header>
    <t.Body>
      {{#each @invoices as |invoice|}}
        <t.Row data-state={{if (is invoice @selected) "selected"}}>
          <t.Cell>
            <Button
              @variant="link"
              class="h-auto p-0 font-medium tabular-nums max-md:min-h-11"
              aria-pressed={{if (is invoice @selected) "true" "false"}}
              {{on "click" (fn @onSelect invoice)}}
            >{{invoice.id}}</Button>
          </t.Cell>
          <t.Cell>{{invoice.customer}}</t.Cell>
          <t.Cell><Badge @variant={{variant invoice.status}}>{{invoice.status}}</Badge></t.Cell>
          <t.Cell class="tabular-nums">{{invoice.due}}</t.Cell>
          <t.Cell class="text-end tabular-nums">{{invoice.amount}}</t.Cell>
        </t.Row>
      {{else}}
        <t.Row>
          <t.Cell colspan="5" class="h-24 text-center text-muted-foreground">
            No invoice matches the search.
          </t.Cell>
        </t.Row>
      {{/each}}
    </t.Body>
  </Table>
</template>

export default InvoicesScreen
