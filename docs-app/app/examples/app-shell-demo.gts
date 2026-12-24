import { Bell, Home, Inbox, Settings } from 'lucide'
import { AppShell, Button, Icon } from '@ember-joinery/ember'

const LINKS = [
  { label: 'Home', icon: Home, current: true },
  { label: 'Inbox', icon: Inbox, current: false },
  { label: 'Settings', icon: Settings, current: false },
]

const ROWS = Array.from({ length: 24 }, (_, index) => `Order #${1042 - index}`)

const current = (value: boolean) => (value ? 'page' : undefined)

<template>
  {{! Joinery's own: shadcn/ui has no app shell. A header over a sidebar, the content and an aside. }}
  <AppShell as |shell|>
    <shell.Header class="gap-3 px-4">
      <span class="text-sm font-semibold">Acme</span>
      <span class="flex-1"></span>
      <Button @variant="ghost" @size="icon" aria-label="Notifications">
        <Icon @icon={{Bell}} />
      </Button>
    </shell.Header>
    <shell.Sidebar class="w-52 border-e p-2">
      <ul class="m-0 flex list-none flex-col gap-1 p-0">
        {{#each LINKS as |link|}}
          <li>
            <a
              href="#"
              aria-current={{current link.current}}
              class="flex items-center gap-2 rounded-md px-2 py-1.5 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent aria-[current=page]:font-medium"
            >
              <Icon @icon={{link.icon}} class="size-4" />
              {{link.label}}
            </a>
          </li>
        {{/each}}
      </ul>
    </shell.Sidebar>
    <shell.Main class="p-6">
      <h1 class="m-0 text-xl font-semibold">Orders</h1>
      <ul class="mt-4 flex list-none flex-col gap-2 p-0">
        {{#each ROWS as |row|}}
          <li class="rounded-md border px-3 py-2 text-sm">{{row}}</li>
        {{/each}}
      </ul>
    </shell.Main>
    <shell.Aside class="hidden w-56 border-s p-4 text-sm lg:block">
      <h2 class="m-0 text-sm font-medium">Activity</h2>
      <p class="mt-2 text-muted-foreground">3 orders shipped today.</p>
    </shell.Aside>
  </AppShell>
</template>
