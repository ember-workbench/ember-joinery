import {
  Button,
  Field,
  FieldContent,
  FieldDescription,
  FieldGroup,
  FieldLabel,
  Input,
  Switch,
} from '@ember-joinery/ember'
import AnnotatedSection from './annotated-section.gts'

<template>
  <AnnotatedSection @title="Password" @description="Use 12 characters or more.">
    <FieldGroup>
      <Field>
        <FieldLabel for="settings-password">Current password</FieldLabel>
        <Input id="settings-password" type="password" autocomplete="current-password" />
      </Field>
      <Field>
        <FieldLabel for="settings-new-password">New password</FieldLabel>
        <Input id="settings-new-password" type="password" autocomplete="new-password" />
      </Field>
    </FieldGroup>
  </AnnotatedSection>
  <AnnotatedSection
    @title="Two-factor authentication"
    @description="A second step each time you sign in."
  >
    <Field @orientation="horizontal">
      <FieldContent>
        <FieldLabel for="settings-two-factor">Authenticator app</FieldLabel>
        <FieldDescription>Fernbank asks for a code from your app.</FieldDescription>
      </FieldContent>
      <Switch id="settings-two-factor" @defaultChecked={{true}} />
    </Field>
  </AnnotatedSection>
  <AnnotatedSection
    @title="Delete account"
    @description="This removes your notes and your tasks. You cannot get them back."
  >
    <Button @variant="destructive" type="button">Delete my account</Button>
  </AnnotatedSection>
</template>
