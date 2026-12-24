import { Home, Search, User } from 'lucide'
import { AppShell, Icon } from '@ember-joinery/ember'

const TABS = [
  { label: 'Home', icon: Home, current: true },
  { label: 'Search', icon: Search, current: false },
  { label: 'Profile', icon: User, current: false },
]

const PHOTOS = Array.from({ length: 18 }, (_, index) => ({
  name: `Photo ${index + 1}`,
  hue: (index * 47) % 360,
}))

const current = (value: boolean) => (value ? 'page' : undefined)
const tint = (hue: number) => `background: oklch(0.72 0.16 ${hue})`

<template>
  {{!
    Fullscreen, as an installed app: only the content scrolls, under both bars. The shell asks
    for glass (data-jn-material), so the bars blur the photos behind them.
  }}
  <AppShell @fullscreen={{true}} data-jn-material="glass" as |shell|>
    <shell.Header @scrollEdge="soft" class="justify-center text-sm font-semibold">
      Library
    </shell.Header>
    <shell.Main>
      <h1 class="sr-only">Library</h1>
      <ul class="m-0 grid list-none grid-cols-3 gap-1 p-1">
        {{#each PHOTOS as |photo|}}
          <li
            class="flex aspect-square items-end rounded-sm p-1 text-xs font-medium text-black"
            style={{tint photo.hue}}
          >{{photo.name}}</li>
        {{/each}}
      </ul>
    </shell.Main>
    <shell.Footer @scrollEdge="soft">
      <nav aria-label="Tabs" class="flex w-full justify-around">
        {{#each TABS as |tab|}}
          <a
            href="#"
            aria-current={{current tab.current}}
            class="flex min-w-16 flex-col items-center gap-0.5 py-1 text-[0.625rem] text-muted-foreground no-underline aria-[current=page]:text-foreground"
          >
            <Icon @icon={{tab.icon}} class="size-5" />
            {{tab.label}}
          </a>
        {{/each}}
      </nav>
    </shell.Footer>
  </AppShell>
</template>
