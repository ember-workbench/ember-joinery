import type { TOC } from '@ember/component/template-only'
import { Mail, Pencil, Phone } from 'lucide'
import { Avatar, Button, Icon, Page } from '@ember-joinery/ember'
import { ACTIVITY, type Contact } from './data.ts'

export interface ContactDetailSignature {
  Args: { contact: Contact }
  Blocks: {
    /** The controls before the title: the split view's toggle and its back button. */
    nav: []
  }
}

/** The detail column: a `Page` for one contact, with its actions, its fields and its activity. */
const ContactDetail: TOC<ContactDetailSignature> = <template>
  <Page as |page|>
    <page.Header>
      <page.Nav>{{yield to="nav"}}</page.Nav>
      {{! The shell's header holds the h1 (the screen). The contact is one level below. }}
      <page.Title @as="h2">{{@contact.name}}</page.Title>
      <page.Description>{{@contact.role}}, {{@contact.company}}</page.Description>
      <page.Actions>
        <Button @variant="outline" @size="sm" class="max-md:h-11">
          <Icon @icon={{Mail}} />
          Email
        </Button>
        <Button @variant="outline" @size="sm" class="max-md:h-11">
          <Icon @icon={{Phone}} />
          Call
        </Button>
        <Button @size="sm" class="max-md:h-11">
          <Icon @icon={{Pencil}} />
          Edit
        </Button>
      </page.Actions>
    </page.Header>
    <page.Body class="flex flex-col gap-6">
      <div class="flex items-center gap-4">
        <Avatar class="size-14" as |avatar|>
          <avatar.Fallback class="bg-primary text-lg text-primary-foreground">
            {{@contact.initials}}
          </avatar.Fallback>
        </Avatar>
        <p class="m-0 text-sm text-muted-foreground">Last contact: {{@contact.lastContact}}</p>
      </div>
      <dl class="m-0 grid grid-cols-[8rem_1fr] gap-x-4 gap-y-3 text-sm">
        <dt class="text-muted-foreground">Email</dt>
        <dd class="m-0 break-all">{{@contact.email}}</dd>
        <dt class="text-muted-foreground">Phone</dt>
        <dd class="m-0">{{@contact.phone}}</dd>
        <dt class="text-muted-foreground">City</dt>
        <dd class="m-0">{{@contact.city}}</dd>
        <dt class="text-muted-foreground">Owner</dt>
        <dd class="m-0">{{@contact.owner}}</dd>
      </dl>
      <section aria-labelledby="contact-activity">
        <h3 id="contact-activity" class="m-0 mb-3 text-sm font-semibold">Activity</h3>
        <ol class="m-0 flex list-none flex-col gap-3 border-s border-border p-0 ps-4 text-sm">
          {{#each ACTIVITY as |entry|}}
            <li>
              <span class="block text-xs text-muted-foreground">{{entry.when}}</span>
              {{entry.what}}
            </li>
          {{/each}}
        </ol>
      </section>
    </page.Body>
  </Page>
</template>

export default ContactDetail
