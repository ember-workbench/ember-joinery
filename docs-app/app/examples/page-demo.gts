import { ArrowLeft, Plus } from 'lucide'
import { Button, Icon, Page } from '@ember-joinery/ember'

const CONTACTS = ['Ada Lovelace', 'Grace Hopper', 'Katherine Johnson']

<template>
  {{! Joinery's own: shadcn/ui has no Page. A header with every part, over a body. }}
  <Page class="w-full rounded-lg border" as |page|>
    <page.Header>
      <page.Nav>
        <Button @variant="ghost" @size="icon" aria-label="Back">
          <Icon @icon={{ArrowLeft}} class="jn-rtl-flip" />
        </Button>
      </page.Nav>
      {{! An h2: the page round it has its own h1. }}
      <page.Title @as="h2">Contacts</page.Title>
      <page.Description>Everyone you have talked to.</page.Description>
      <page.Actions>
        <Button @size="sm"><Icon @icon={{Plus}} />Add contact</Button>
      </page.Actions>
    </page.Header>
    <page.Body>
      <ul class="m-0 flex list-none flex-col gap-2 p-0 text-sm">
        {{#each CONTACTS as |contact|}}
          <li class="rounded-md border px-3 py-2">{{contact}}</li>
        {{/each}}
      </ul>
    </page.Body>
  </Page>
</template>
