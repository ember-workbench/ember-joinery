import { Leaf } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import { PRODUCT, QUOTE } from './data.ts'

// The brand half: the product's name at the top, and a quote at the bottom.
<template>
  <div class="flex h-full flex-col justify-between p-10 box-border">
    <p class="m-0 flex items-center gap-2 text-lg font-semibold">
      <Icon @icon={{Leaf}} class="size-5" />
      {{PRODUCT}}
    </p>
    <figure class="m-0 max-w-md">
      <blockquote class="m-0 text-lg leading-relaxed">“{{QUOTE.text}}”</blockquote>
      <figcaption class="mt-4 text-sm">
        <span class="font-medium">{{QUOTE.author}}</span>,
        {{QUOTE.role}}
      </figcaption>
    </figure>
  </div>
</template>
