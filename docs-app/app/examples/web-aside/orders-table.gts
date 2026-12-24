import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Badge, Button, Table } from '@ember-joinery/ember'
import { STATUSES, type Order } from './data.ts'

const variant = (status: string) =>
  status === 'ordered' ? 'default' : status === 'received' ? 'secondary' : 'outline'
const label = (status: string) => STATUSES.find(entry => entry.value === status)?.label
const is = (order: Order, selected: Order) => order === selected

export interface OrdersTableSignature {
  Args: {
    orders: Order[]
    /** The order that the inspector shows. */
    selected: Order
    /** The status of an order now: the inspector changes it. */
    statusOf: (order: Order) => string
    onSelect: (order: Order) => void
  }
}

/** The table of orders. The button in each row selects its order, which the inspector shows. */
const OrdersTable: TOC<OrdersTableSignature> = <template>
  <Table aria-label="Orders" as |t|>
    <t.Header>
      <t.Row>
        <t.Head>Order</t.Head>
        <t.Head>Supplier</t.Head>
        <t.Head>Status</t.Head>
        <t.Head class="max-md:hidden">Placed</t.Head>
        <t.Head class="text-end">Total</t.Head>
      </t.Row>
    </t.Header>
    <t.Body>
      {{#each @orders as |order|}}
        <t.Row data-state={{if (is order @selected) "selected"}}>
          <t.Cell>
            <Button
              @variant="link"
              class="h-auto p-0 font-medium tabular-nums max-md:min-h-11"
              aria-pressed={{if (is order @selected) "true" "false"}}
              {{on "click" (fn @onSelect order)}}
            >{{order.id}}</Button>
          </t.Cell>
          <t.Cell>{{order.supplier}}</t.Cell>
          <t.Cell>
            {{#let (@statusOf order) as |status|}}
              <Badge @variant={{variant status}}>{{label status}}</Badge>
            {{/let}}
          </t.Cell>
          <t.Cell class="tabular-nums max-md:hidden">{{order.placed}}</t.Cell>
          <t.Cell class="text-end tabular-nums">{{order.total}}</t.Cell>
        </t.Row>
      {{/each}}
    </t.Body>
  </Table>
</template>

export default OrdersTable
