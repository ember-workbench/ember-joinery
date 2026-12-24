const tint = hue => `background: oklch(0.72 0.16 ${hue})`
const photos = count => Array.from({ length: count }, (_, index) => index + 1)

<template>
  {{#if @model}}
    <ul class="m-0 grid list-none grid-cols-3 gap-1 p-1">
      {{#each (photos @model.count) as |photo|}}
        <li
          class="flex aspect-square items-end rounded-sm p-1 text-xs font-medium text-black"
          style={{tint @model.hue}}
        >{{photo}}</li>
      {{/each}}
    </ul>
  {{else}}
    <p class="p-4 text-sm">The library has no such album.</p>
  {{/if}}
</template>
