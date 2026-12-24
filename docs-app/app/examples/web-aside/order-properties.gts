import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { Select, Separator } from '@ember-joinery/ember'
import { ACTIVITY, STATUSES, type Order } from './data.ts'

export interface OrderPropertiesSignature {
  Args: {
    order: Order
    /** The status of the order now. */
    status: string
    onStatus: (order: Order, status: string) => void
  }
}

/** The body of the inspector: the status, the fields and the activity of the selected order. */
const OrderProperties: TOC<OrderPropertiesSignature> = <template>
  <div class="flex flex-col gap-4 text-sm">
    <p class="m-0 text-2xl font-semibold tabular-nums">{{@order.total}}</p>
    <div class="flex flex-col gap-1.5">
      <span id="order-status-label" class="text-xs font-medium">Status</span>
      <Select @name="status" @value={{@status}} @onValueChange={{fn @onStatus @order}} as |s|>
        <s.Trigger class="w-full max-md:h-11" aria-labelledby="order-status-label">
          <s.Value />
        </s.Trigger>
        <s.Content>
          {{#each STATUSES as |entry|}}
            <s.Item @value={{entry.value}}>{{entry.label}}</s.Item>
          {{/each}}
        </s.Content>
      </Select>
    </div>
    <Separator />
    <dl class="m-0 grid grid-cols-[auto_1fr] gap-x-4 gap-y-2">
      <dt>Supplier</dt>
      <dd class="m-0 text-end font-medium">{{@order.supplier}}</dd>
      <dt>Items</dt>
      <dd class="m-0 text-end font-medium tabular-nums">{{@order.items}}</dd>
      <dt>Placed</dt>
      <dd class="m-0 text-end font-medium">{{@order.placed}}</dd>
      <dt>Expected</dt>
      <dd class="m-0 text-end font-medium">{{@order.expected}}</dd>
      <dt>Buyer</dt>
      <dd class="m-0 text-end font-medium">{{@order.buyer}}</dd>
      <dt>Warehouse</dt>
      <dd class="m-0 text-end font-medium">{{@order.warehouse}}</dd>
    </dl>
    <Separator />
    <section aria-labelledby="order-activity">
      <h3 id="order-activity" class="m-0 mb-3 text-sm font-semibold">Activity</h3>
      <ol class="m-0 flex list-none flex-col gap-3 p-0">
        {{#each ACTIVITY as |entry|}}
          <li>
            <span class="block text-xs tabular-nums">{{entry.when}}</span>
            {{entry.what}}
          </li>
        {{/each}}
      </ol>
    </section>
  </div>
</template>

export default OrderProperties
