import { Badge, Card } from '@ember-joinery/ember'
import { PROJECTS } from './data.ts'

const variant = (status: unknown) =>
  status === 'At risk' ? 'default' : status === 'In review' ? 'secondary' : 'outline'

// The Home screen: a grid of project cards. One column on a phone, three on a wide screen.
<template>
  <ul class="m-0 grid list-none gap-4 p-0 sm:grid-cols-2 lg:grid-cols-3">
    {{#each PROJECTS as |project|}}
      <li>
        <Card class="h-full" as |c|>
          <c.Header>
            <c.Title>{{project.name}}</c.Title>
            <c.Description>{{project.client}}</c.Description>
            <c.Action>
              <Badge @variant={{variant project.status}}>{{project.status}}</Badge>
            </c.Action>
          </c.Header>
          <c.Content class="text-sm tabular-nums">
            {{project.done}}
            of
            {{project.tasks}}
            tasks done
          </c.Content>
          <c.Footer class="text-sm text-muted-foreground">Due {{project.due}}</c.Footer>
        </Card>
      </li>
    {{/each}}
  </ul>
</template>
