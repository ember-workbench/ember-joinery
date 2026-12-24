import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ChevronRight } from 'lucide'
import { Icon, Item } from '@ember-joinery/ember'
import type { Entry } from './data.ts'

export interface EntryListSignature {
  Args: {
    entries: Entry[]
    /** Pushes the screen of an entry. It gets the click, to stop the link. */
    onOpen: (entry: Entry, event: Event) => void
  }
}

/** The first screen of a tab: each entry is a row that pushes its screen. */
const EntryList: TOC<EntryListSignature> = <template>
  <ul class="m-0 list-none p-0">
    {{#each @entries as |entry|}}
      <li class="border-b border-border last:border-b-0">
        <Item
          @as="a"
          href="#"
          class="min-h-11 rounded-none text-foreground no-underline"
          {{on "click" (fn @onOpen entry)}}
          as |item|
        >
          <item.Content>
            <item.Title>{{entry.title}}</item.Title>
            <item.Description>{{entry.note}}</item.Description>
          </item.Content>
          <item.Actions>
            <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 text-muted-foreground" />
          </item.Actions>
        </Item>
      </li>
    {{/each}}
  </ul>
</template>

export default EntryList
