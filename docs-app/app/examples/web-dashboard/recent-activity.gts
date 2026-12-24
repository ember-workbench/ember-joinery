import { Badge, Card, Table } from '@ember-joinery/ember'
import { ACTIVITY } from './data.ts'

// The recent activity: a table in a region that scrolls it sideways on a narrow screen. The
// region has a name and is in the tab order, so the keyboard can scroll it.
<template>
  <Card as |c|>
    <c.Header>
      <c.Title id="web-dashboard-activity">Recent activity</c.Title>
      <c.Description>The last 12 billing events</c.Description>
    </c.Header>
    <c.Content>
      <div
        role="region"
        aria-labelledby="web-dashboard-activity"
        tabindex="0"
        class="overflow-x-auto rounded-md focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
      >
        <div class="min-w-[40rem]">
          <Table aria-labelledby="web-dashboard-activity" as |t|>
            <t.Header>
              <t.Row>
                <t.Head>Event</t.Head>
                <t.Head>Account</t.Head>
                <t.Head>Plan</t.Head>
                <t.Head>Date</t.Head>
                <t.Head class="text-end">Amount</t.Head>
              </t.Row>
            </t.Header>
            <t.Body>
              {{#each ACTIVITY as |entry|}}
                <t.Row>
                  <t.Cell class="font-medium">{{entry.event}}</t.Cell>
                  <t.Cell>{{entry.account}}</t.Cell>
                  <t.Cell><Badge @variant="outline">{{entry.plan}}</Badge></t.Cell>
                  <t.Cell class="tabular-nums">{{entry.date}}</t.Cell>
                  <t.Cell class="text-end tabular-nums">{{entry.amount}}</t.Cell>
                </t.Row>
              {{/each}}
            </t.Body>
          </Table>
        </div>
      </div>
    </c.Content>
  </Card>
</template>
