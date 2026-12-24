import { FOOTER_LINKS, PRODUCT } from './data.ts'

// The content of the footer: plain text and links, at the end of the page.
<template>
  <div
    class="mx-auto flex w-full max-w-6xl flex-wrap items-center justify-between gap-x-6 gap-y-2 px-4 text-sm box-border"
  >
    <p class="m-0">© 2026 {{PRODUCT}} Studio Tools</p>
    <nav aria-label="Footer" class="flex gap-4">
      {{#each FOOTER_LINKS as |link|}}
        <a href="#" class="flex items-center text-foreground underline max-md:min-h-11">{{link}}</a>
      {{/each}}
    </nav>
  </div>
</template>
