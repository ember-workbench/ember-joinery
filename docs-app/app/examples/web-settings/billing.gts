import { Button, Field, FieldDescription, FieldLabel, Input, Progress } from '@ember-joinery/ember'
import AnnotatedSection from './annotated-section.gts'
import { INVOICES } from './data.ts'

<template>
  <AnnotatedSection @title="Plan" @description="You pay for each seat, each month.">
    <div class="flex flex-col gap-3 text-sm">
      <div class="flex items-center justify-between gap-2">
        <span class="font-medium">Team plan</span>
        <span>$16 for each seat</span>
      </div>
      <Progress @value={{75}} aria-label="Seats in use" />
      <p class="m-0 text-muted-foreground">6 of 8 seats are in use.</p>
      <Button @variant="outline" type="button" class="self-start">Change the plan</Button>
    </div>
  </AnnotatedSection>
  <AnnotatedSection @title="Payment method" @description="The card that pays each invoice.">
    <Field>
      <FieldLabel for="settings-billing-email">Billing email</FieldLabel>
      <Input id="settings-billing-email" type="email" @defaultValue="accounts@fernbank.test" />
      <FieldDescription>A card that ends in 4242 pays on the first day of the month.</FieldDescription>
    </Field>
  </AnnotatedSection>
  <AnnotatedSection @title="Invoices" @description="The last four invoices.">
    <ul class="m-0 flex list-none flex-col divide-y p-0 text-sm divide-border">
      {{#each INVOICES as |invoice|}}
        <li class="flex items-center justify-between gap-4 py-2 first:pt-0 last:pb-0">
          <span class="font-medium">{{invoice.id}}</span>
          <span class="text-muted-foreground">{{invoice.date}}</span>
          <span class="tabular-nums">{{invoice.amount}}</span>
        </li>
      {{/each}}
    </ul>
  </AnnotatedSection>
</template>
