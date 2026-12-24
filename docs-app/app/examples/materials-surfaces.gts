const SURFACES = [
  { name: 'bar', text: 'text-foreground' },
  { name: 'sidebar', text: 'text-sidebar-foreground' },
  { name: 'sheet', text: 'text-popover-foreground' },
  { name: 'popover', text: 'text-popover-foreground' },
  { name: 'hud', text: '' },
]

<template>
  {{! The five surfaces, as glass: each is a thickness and a colour of its own. }}
  <div
    data-jn-material="glass"
    class="grid w-full grid-cols-2 gap-4 rounded-xl p-6 sm:grid-cols-5"
    style="background: linear-gradient(120deg, oklch(0.75 0.18 150), oklch(0.65 0.2 265), oklch(0.7 0.2 20))"
  >
    {{#each SURFACES as |surface|}}
      <div
        class="jn-material rounded-lg p-4 text-sm font-medium {{surface.text}}"
        data-material={{surface.name}}
      >{{surface.name}}</div>
    {{/each}}
  </div>
</template>
