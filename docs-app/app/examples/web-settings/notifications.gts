import type { TOC } from '@ember/component/template-only'
import {
  Field,
  FieldContent,
  FieldDescription,
  FieldGroup,
  FieldLabel,
  Select,
  Switch,
} from '@ember-joinery/ember'
import AnnotatedSection from './annotated-section.gts'
import { EMAIL_NOTIFICATIONS, PUSH_NOTIFICATIONS } from './data.ts'

type Notification = (typeof EMAIL_NOTIFICATIONS)[number]

/** A list of switches, each with a label and a description. */
const Switches: TOC<{ Args: { items: Notification[] } }> = <template>
  <FieldGroup>
    {{#each @items as |item|}}
      <Field @orientation="horizontal">
        <FieldContent>
          <FieldLabel for="settings-notify-{{item.id}}">{{item.label}}</FieldLabel>
          <FieldDescription>{{item.description}}</FieldDescription>
        </FieldContent>
        <Switch id="settings-notify-{{item.id}}" @defaultChecked={{item.on}} />
      </Field>
    {{/each}}
  </FieldGroup>
</template>

<template>
  <AnnotatedSection @title="Email" @description="Messages to ada@fernbank.test.">
    <Switches @items={{EMAIL_NOTIFICATIONS}} />
  </AnnotatedSection>
  <AnnotatedSection @title="Push" @description="Notifications on your phone and your desktop.">
    <Switches @items={{PUSH_NOTIFICATIONS}} />
  </AnnotatedSection>
  <AnnotatedSection @title="Digest" @description="A summary of the activity you did not see.">
    <Field>
      <FieldLabel for="settings-digest">Send the digest</FieldLabel>
      <Select @defaultValue="weekly" as |s|>
        <s.Trigger id="settings-digest"><s.Value /></s.Trigger>
        <s.Content>
          <s.Item @value="daily">Each day</s.Item>
          <s.Item @value="weekly">Each Monday</s.Item>
          <s.Item @value="never">Never</s.Item>
        </s.Content>
      </Select>
    </Field>
  </AnnotatedSection>
</template>
