import { LinkTo } from '@ember/routing'
import { NavigationBarLargeTitle } from '@ember-joinery/ember'
import { ALBUMS } from '../../albums'

<template>
  <NavigationBarLargeTitle>Library</NavigationBarLargeTitle>
  <ul class="divide-y divide-border px-4">
    {{#each ALBUMS as |album|}}
      <li>
        <LinkTo
          @route="library.album"
          @model={{album.id}}
          class="flex min-h-11 items-center justify-between py-3 text-sm text-foreground no-underline"
        >
          <span class="font-medium">{{album.name}}</span>
          <span>{{album.count}} photos</span>
        </LinkTo>
      </li>
    {{/each}}
  </ul>
</template>
