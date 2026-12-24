import { Button, Input, Label, Page } from '@ember-joinery/ember'

<template>
  {{! The settings variant: the body is a readable column, and the title lines up with it. }}
  <Page @variant="settings" class="w-full rounded-lg border" as |page|>
    <page.Header>
      <page.Title>Profile</page.Title>
      <page.Description>How other people see you.</page.Description>
    </page.Header>
    <page.Body>
      <form class="flex flex-col gap-4">
        <div class="flex flex-col gap-2">
          <Label for="page-settings-name">Name</Label>
          <Input id="page-settings-name" value="Ada Lovelace" />
        </div>
        <div class="flex flex-col gap-2">
          <Label for="page-settings-email">Email</Label>
          <Input id="page-settings-email" type="email" value="ada@example.com" />
        </div>
        <div><Button type="submit">Save</Button></div>
      </form>
    </page.Body>
  </Page>
</template>
