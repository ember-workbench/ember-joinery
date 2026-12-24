import {
  Field,
  FieldDescription,
  FieldGroup,
  FieldLabel,
  Input,
  Select,
  Textarea,
} from '@ember-joinery/ember'
import AnnotatedSection from './annotated-section.gts'
import { TIME_ZONES } from './data.ts'

<template>
  <AnnotatedSection @title="Public profile" @description="Your teammates see this on each note.">
    <FieldGroup>
      <Field>
        <FieldLabel for="settings-name">Name</FieldLabel>
        <Input id="settings-name" @defaultValue="Ada Okafor" autocomplete="name" />
      </Field>
      <Field>
        <FieldLabel for="settings-username">Username</FieldLabel>
        <Input id="settings-username" @defaultValue="ada" autocomplete="username" />
        <FieldDescription>fernbank.test/ada</FieldDescription>
      </Field>
      <Field>
        <FieldLabel for="settings-bio">Bio</FieldLabel>
        <Textarea
          id="settings-bio"
          rows="3"
          @defaultValue="Product lead. I write the release notes."
        />
      </Field>
    </FieldGroup>
  </AnnotatedSection>
  <AnnotatedSection @title="Contact" @description="Fernbank sends messages to this address.">
    <FieldGroup>
      <Field>
        <FieldLabel for="settings-email">Email</FieldLabel>
        <Input
          id="settings-email"
          type="email"
          @defaultValue="ada@fernbank.test"
          autocomplete="email"
        />
      </Field>
      <Field>
        <FieldLabel for="settings-time-zone">Time zone</FieldLabel>
        <Select @defaultValue="Lagos (WAT)" as |s|>
          <s.Trigger id="settings-time-zone"><s.Value /></s.Trigger>
          <s.Content>
            {{#each TIME_ZONES as |zone|}}
              <s.Item @value={{zone}}>{{zone}}</s.Item>
            {{/each}}
          </s.Content>
        </Select>
      </Field>
    </FieldGroup>
  </AnnotatedSection>
</template>
