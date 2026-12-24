import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Avatar, Input } from '@ember-joinery/ember'
import type { Contact } from './data.ts'

const current = (contact: Contact, selected: Contact) => (contact === selected ? 'page' : undefined)

export interface ContactListSignature {
  Args: {
    /** The contacts that match the search. */
    contacts: Contact[]
    /** The contact that the detail shows. */
    selected: Contact
    /** Called with the text of the search field each time it changes. */
    onSearch: (query: string) => void
    /** Shows a contact. It gets the click, to stop the link. */
    onSelect: (contact: Contact, event?: Event) => void
  }
}

/** The list column: a search field that stays at the top, and one link for each contact. */
const ContactList: TOC<ContactListSignature> = <template>
  <div class="sticky top-0 z-10 border-b border-border bg-background p-2">
    <Input
      @name="search"
      @onValueChange={{@onSearch}}
      type="search"
      aria-label="Search contacts"
      placeholder="Search contacts"
      class="max-md:h-11"
    />
  </div>
  <ul aria-label="Contacts" class="m-0 flex list-none flex-col gap-1 p-2">
    {{#each @contacts key="id" as |contact|}}
      <li>
        <a
          href="#"
          aria-current={{current contact @selected}}
          class="flex min-h-14 items-center gap-3 rounded-md px-2 text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent"
          {{on "click" (fn @onSelect contact)}}
        >
          <Avatar class="size-8" as |avatar|>
            <avatar.Fallback class="bg-primary text-xs text-primary-foreground">
              {{contact.initials}}
            </avatar.Fallback>
          </Avatar>
          <span class="grid min-w-0 flex-1 leading-tight">
            <span class="truncate text-sm font-medium" data-name>{{contact.name}}</span>
            <span class="truncate text-xs">{{contact.company}}</span>
          </span>
        </a>
      </li>
    {{else}}
      <li class="p-4 text-center text-sm text-muted-foreground">No contact matches the search.</li>
    {{/each}}
  </ul>
</template>

export default ContactList
