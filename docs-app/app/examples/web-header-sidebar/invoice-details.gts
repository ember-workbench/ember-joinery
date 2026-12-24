import type { TOC } from '@ember/component/template-only'
import { Download, Send } from 'lucide'
import { Badge, Button, Icon, Separator } from '@ember-joinery/ember'
import type { Invoice } from './data.ts'

/** The content of the shell's aside: the details of the selected invoice. */
const InvoiceDetails: TOC<{ Args: { invoice: Invoice } }> = <template>
  <div class="flex flex-col gap-4 p-4 text-sm">
    <div class="flex items-center justify-between gap-2">
      <h2 class="m-0 text-base font-semibold tabular-nums">{{@invoice.id}}</h2>
      <Badge @variant="outline">{{@invoice.status}}</Badge>
    </div>
    <p class="m-0 text-2xl font-semibold tabular-nums">{{@invoice.amount}}</p>
    <Separator />
    <dl class="m-0 grid grid-cols-[auto_1fr] gap-x-4 gap-y-2">
      <dt>Customer</dt>
      <dd class="m-0 text-end font-medium">{{@invoice.customer}}</dd>
      <dt>Issued</dt>
      <dd class="m-0 text-end font-medium">{{@invoice.issued}}</dd>
      <dt>Due</dt>
      <dd class="m-0 text-end font-medium">{{@invoice.due}}</dd>
      <dt>Method</dt>
      <dd class="m-0 text-end font-medium">{{@invoice.method}}</dd>
    </dl>
    <Separator />
    <div class="flex flex-col gap-2">
      <Button><Icon @icon={{Send}} class="jn-rtl-flip" />Send reminder</Button>
      <Button @variant="outline"><Icon @icon={{Download}} />Download PDF</Button>
    </div>
  </div>
</template>

export default InvoiceDetails
