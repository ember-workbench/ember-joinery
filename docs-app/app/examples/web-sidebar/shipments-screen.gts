import { Badge, Table } from '@ember-joinery/ember'
import { SHIPMENTS } from './data.ts'

const variant = (status: string | undefined) =>
  status === 'Delayed' ? 'default' : status === 'Delivered' ? 'secondary' : 'outline'

// The Shipments screen: a table. The Table scrolls sideways where it is too wide.
<template>
  <Table aria-label="Shipments" as |t|>
    <t.Header>
      <t.Row>
        <t.Head>Shipment</t.Head>
        <t.Head>Customer</t.Head>
        <t.Head>Destination</t.Head>
        <t.Head>Carrier</t.Head>
        <t.Head>Status</t.Head>
        <t.Head class="text-end">ETA</t.Head>
      </t.Row>
    </t.Header>
    <t.Body>
      {{#each SHIPMENTS as |shipment|}}
        <t.Row>
          <t.Cell class="font-medium tabular-nums">{{shipment.id}}</t.Cell>
          <t.Cell>{{shipment.customer}}</t.Cell>
          <t.Cell>{{shipment.destination}}</t.Cell>
          <t.Cell>{{shipment.carrier}}</t.Cell>
          <t.Cell><Badge @variant={{variant shipment.status}}>{{shipment.status}}</Badge></t.Cell>
          <t.Cell class="text-end tabular-nums">{{shipment.eta}}</t.Cell>
        </t.Row>
      {{/each}}
    </t.Body>
  </Table>
</template>
