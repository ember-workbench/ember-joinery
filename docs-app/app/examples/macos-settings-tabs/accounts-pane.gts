import { Plus } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'
import { ACCOUNTS } from './data.ts'

<template>
  <div class="flex flex-col gap-4">
    <ul
      aria-label="Accounts"
      class="m-0 list-none divide-y rounded-lg border bg-card p-0 text-card-foreground border-border divide-border"
    >
      {{#each ACCOUNTS key="id" as |account|}}
        <li class="flex min-h-14 items-center justify-between gap-4 px-4 py-2">
          <span class="flex min-w-0 flex-col">
            <span class="truncate text-sm font-medium">{{account.name}}</span>
            <span class="truncate text-xs text-muted-foreground">{{account.email}}
              &middot;
              {{account.kind}}</span>
          </span>
          <Button
            @variant="outline"
            @size="sm"
            aria-label="Sign out of {{account.email}}"
            class="max-md:h-11"
          >Sign out</Button>
        </li>
      {{/each}}
    </ul>
    <div>
      <Button @variant="outline" @size="sm" class="max-md:h-11">
        <Icon @icon={{Plus}} />
        Add account
      </Button>
    </div>
  </div>
</template>
