import { AppShell } from '@ember-joinery/ember'

const SECTIONS = ['Overview', 'Customers', 'Invoices', 'Reports']

<template>
  {{! The alt layout: the sidebar runs the full height, and the header is beside it. }}
  <AppShell @layout="alt" as |shell|>
    <shell.Header class="px-4 text-sm font-medium">Overview</shell.Header>
    <shell.Sidebar class="w-48 border-e bg-sidebar p-3 text-sm text-sidebar-foreground">
      <p class="m-0 mb-3 font-semibold">Acme</p>
      <ul class="m-0 flex list-none flex-col gap-2 p-0">
        {{#each SECTIONS as |section|}}
          <li><a href="#" class="text-sidebar-foreground no-underline">{{section}}</a></li>
        {{/each}}
      </ul>
    </shell.Sidebar>
    <shell.Main class="p-6 text-sm">
      <h1 class="m-0 text-xl font-semibold">Overview</h1>
      <p class="mt-2 text-muted-foreground">The header starts beside the sidebar.</p>
    </shell.Main>
  </AppShell>
</template>
