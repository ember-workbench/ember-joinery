import { Page, Tabs } from '@ember-joinery/ember'

const EVENTS = Array.from({ length: 16 }, (_, index) => `Event ${index + 1}`)

<template>
  {{! A sticky header, with tabs in its footer: the body scrolls under it. }}
  <div class="h-80 w-full overflow-auto rounded-lg border">
    <Tabs @defaultValue="all" as |tabs|>
      <Page as |page|>
        <page.Header @sticky={{true}}>
          <page.Title @as="h2">Activity</page.Title>
          <page.HeaderFooter>
            <tabs.List>
              <tabs.Trigger @value="all">All</tabs.Trigger>
              <tabs.Trigger @value="mentions">Mentions</tabs.Trigger>
            </tabs.List>
          </page.HeaderFooter>
        </page.Header>
        <page.Body>
          <tabs.Content @value="all">
            <ul class="m-0 flex list-none flex-col gap-2 p-0 text-sm">
              {{#each EVENTS as |event|}}
                <li class="rounded-md border px-3 py-2">{{event}}</li>
              {{/each}}
            </ul>
          </tabs.Content>
          <tabs.Content @value="mentions">
            <p class="m-0 text-sm text-muted-foreground">No mentions yet.</p>
          </tabs.Content>
        </page.Body>
      </Page>
    </Tabs>
  </div>
</template>
