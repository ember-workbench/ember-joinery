import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronDown, MoreHorizontal } from 'lucide'
import { Button, DropdownMenu, Icon, Input } from '@ember-joinery/ember'
import { DataTable, type DefaultFeatures, type Table } from '@ember-joinery/data-table'

// Shown right to left (the frame's RTL switch, or dir="rtl" on any ancestor), in upstream's
// Arabic: its preview opens in Arabic, and the frame has no language picker. These are its
// strings (upstream's `t`), and `language` is the one `data-lang` names on the menus.
const text = {
  filterEmails: 'تصفية البريد الإلكتروني...',
  columns: 'الأعمدة',
  status: 'الحالة',
  email: 'البريد الإلكتروني',
  amount: 'المبلغ',
  actions: 'الإجراءات',
  copyPaymentId: 'نسخ معرف الدفع',
  viewCustomer: 'عرض العميل',
  viewPaymentDetails: 'عرض تفاصيل الدفع',
  selectAll: 'تحديد الكل',
  selectRow: 'تحديد الصف',
  openMenu: 'فتح القائمة',
  noResults: 'لا توجد نتائج.',
  rowsSelected: 'من',
  rowsSelectedSuffix: 'صف(وف) محدد.',
  previous: 'السابق',
  next: 'التالي',
  success: 'ناجح',
  processing: 'قيد المعالجة',
  failed: 'فشل',
  pending: 'قيد الانتظار',
}
const language = 'ar'

const data: Payment[] = [
  {
    id: 'm5gr84i9',
    amount: 316,
    status: 'success',
    email: 'ken99@example.com',
  },
  {
    id: '3u1reuv4',
    amount: 242,
    status: 'success',
    email: 'Abe45@example.com',
  },
  {
    id: 'derv1ws0',
    amount: 837,
    status: 'processing',
    email: 'Monserrat44@example.com',
  },
  {
    id: '5kma53ae',
    amount: 874,
    status: 'success',
    email: 'Silas22@example.com',
  },
  {
    id: 'bhqecj4p',
    amount: 721,
    status: 'failed',
    email: 'carmella@example.com',
  },
]

type Payment = {
  id: string
  amount: number
  status: 'pending' | 'processing' | 'success' | 'failed'
  email: string
}

type Payments = Table<DefaultFeatures, Payment>

const copyPaymentId = (payment: Payment) => navigator.clipboard.writeText(payment.id)
const formatted = (amount: number) =>
  new Intl.NumberFormat('ar-SA', {
    style: 'currency',
    currency: 'USD',
  }).format(amount)
const statusMap: Record<string, string> = {
  success: text.success,
  processing: text.processing,
  failed: text.failed,
  pending: text.pending,
}
const statusOf = (status: unknown) => statusMap[String(status)]
const emailFilter = (table: Payments) =>
  (table.getColumn('email')?.getFilterValue() as string) ?? ''
const filterEmails = (table: Payments, value: string) =>
  table.getColumn('email')?.setFilterValue(value)
const hideableColumns = (table: Payments) =>
  table.getAllColumns().filter(column => column.getCanHide())
const not = (value: boolean) => !value

// The columns are in the template, as in the Data Table example, with upstream's Arabic. The
// selection column takes the names of its checkboxes, and <:empty> says "No results.".
<template>
  <DataTable @data={{data}} @tableClass="overflow-hidden rounded-md border" class="w-full">
    <:columns as |t|>
      <t.SelectionColumn @selectAllLabel={{text.selectAll}} @selectRowLabel={{text.selectRow}} />
      <t.Column @id="status" @label={{text.status}}>
        <:cell as |c|><div class="capitalize">{{statusOf c.value}}</div></:cell>
      </t.Column>
      <t.Column @id="email" @label={{text.email}} @sortable={{true}} @filter="includesString">
        <:cell as |c|><div class="lowercase">{{c.value}}</div></:cell>
      </t.Column>
      <t.Column @id="amount" @label={{text.amount}}>
        <:cell as |c|><div class="font-medium">{{formatted c.value}}</div></:cell>
      </t.Column>
      <t.Column @id="actions" @label={{text.actions}} @sortable={{false}} @hideable={{false}}>
        <:header as |h|><span class="sr-only">{{h.label}}</span></:header>
        <:cell as |c|>
          <DropdownMenu as |m|>
            <Button @variant="ghost" @size="icon-xs" {{m.trigger}}>
              <span class="sr-only">{{text.openMenu}}</span>
              <Icon @icon={{MoreHorizontal}} />
            </Button>
            <m.Content @align="end" class="w-40" data-lang={{language}}>
              <m.Group>
                <m.Label>{{text.actions}}</m.Label>
                <m.Item {{on "click" (fn copyPaymentId c.row)}}>
                  {{text.copyPaymentId}}
                </m.Item>
              </m.Group>
              <m.Separator />
              <m.Group>
                <m.Item>{{text.viewCustomer}}</m.Item>
                <m.Item>{{text.viewPaymentDetails}}</m.Item>
              </m.Group>
            </m.Content>
          </DropdownMenu>
        </:cell>
      </t.Column>
    </:columns>
    <:toolbar as |dt|>
      <div class="flex items-center gap-2 py-4">
        <Input
          placeholder={{text.filterEmails}}
          @value={{emailFilter dt.table}}
          @onValueChange={{fn filterEmails dt.table}}
          class="max-w-sm"
          {{dt.filter "email"}}
        />
        <DropdownMenu {{dt.viewOptions}} as |m|>
          <Button @variant="outline" class="ms-auto" {{m.trigger}}>
            {{text.columns}}
            <Icon @icon={{ChevronDown}} />
          </Button>
          <m.Content @align="start" data-lang={{language}}>
            <m.Group>
              {{#each (hideableColumns dt.table) key="id" as |column|}}
                <m.CheckboxItem
                  class="capitalize"
                  @checked={{(column.getIsVisible)}}
                  @onCheckedChange={{column.toggleVisibility}}
                >
                  {{column.id}}
                </m.CheckboxItem>
              {{/each}}
            </m.Group>
          </m.Content>
        </DropdownMenu>
      </div>
    </:toolbar>
    <:empty>{{text.noResults}}</:empty>
    <:footer as |dt|>
      <div class="flex items-center justify-end gap-2 py-4">
        <div class="flex-1 text-sm text-muted-foreground">
          {{#let
            (dt.table.getFilteredSelectedRowModel) (dt.table.getFilteredRowModel)
            as |selected filtered|
          }}
            {{selected.rows.length}}
            {{text.rowsSelected}}
            {{filtered.rows.length}}
            {{text.rowsSelectedSuffix}}
          {{/let}}
        </div>
        <div class="flex gap-2">
          <Button
            @variant="outline"
            @size="sm"
            disabled={{not (dt.table.getCanPreviousPage)}}
            {{on "click" dt.table.previousPage}}
            {{dt.previousPage}}
          >
            {{text.previous}}
          </Button>
          <Button
            @variant="outline"
            @size="sm"
            disabled={{not (dt.table.getCanNextPage)}}
            {{on "click" dt.table.nextPage}}
            {{dt.nextPage}}
          >
            {{text.next}}
          </Button>
        </div>
      </div>
    </:footer>
  </DataTable>
</template>
