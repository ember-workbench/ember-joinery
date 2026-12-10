import { CodeBlock } from '@ember-joinery/code-block'

// The two variants of one example: the caller gives each its code and its note.
const variants = [
  {
    name: 'veneer',
    label: 'Veneer',
    lang: 'gts',
    note: 'Veneer is not released yet.',
    code: `<template>
  <Tags @tags={{["ember" "ssr"]}} />
</template>`,
  },
  {
    name: 'stock',
    label: 'Stock Ember',
    lang: 'gts',
    code: `<template>
  <Tags @tags={{array "ember" "ssr"}} />
</template>`,
  },
]

<template>
  <div class="flex w-full max-w-md flex-col gap-4">
    <CodeBlock @name="first" @variants={{variants}} />
    <CodeBlock @name="second" @variants={{variants}} />
  </div>
</template>
