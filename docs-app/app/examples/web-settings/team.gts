import { Badge, Button, Field, FieldLabel, Input } from '@ember-joinery/ember'
import AnnotatedSection from './annotated-section.gts'
import { MEMBERS } from './data.ts'

<template>
  <AnnotatedSection @title="Members" @description="6 of 8 seats are in use.">
    <ul class="m-0 flex list-none flex-col divide-y p-0 text-sm divide-border">
      {{#each MEMBERS as |member|}}
        <li class="flex items-center justify-between gap-4 py-2 first:pt-0 last:pb-0">
          <span class="flex min-w-0 flex-col">
            <span class="truncate font-medium">{{member.name}}</span>
            <span class="truncate text-muted-foreground">{{member.email}}</span>
          </span>
          <Badge @variant="outline">{{member.role}}</Badge>
        </li>
      {{/each}}
    </ul>
  </AnnotatedSection>
  <AnnotatedSection @title="Invite" @description="An invitation is good for seven days.">
    <Field>
      <FieldLabel for="settings-invite">Email address</FieldLabel>
      <div class="flex gap-2">
        <Input id="settings-invite" type="email" placeholder="name@fernbank.test" />
        <Button type="button">Send</Button>
      </div>
    </Field>
  </AnnotatedSection>
</template>
