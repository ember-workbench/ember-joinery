import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon } from '@ember-joinery/ember'
import { MAILBOXES, type Mailbox } from './data.ts'

const current = (id: string, mailbox: string) => (id === mailbox ? 'page' : undefined)
const ofKind = (kind: Mailbox['kind']) => MAILBOXES.filter(mailbox => mailbox.kind === kind)

export interface FolderListSignature {
  Args: {
    /** The id of the mailbox that shows. */
    current: string
    /** The number of unread messages in a mailbox. */
    unreadIn: (id: string) => number
    /** Shows a mailbox. It gets the click, to stop the link. */
    onMailbox: (id: string, event?: Event) => void
  }
}

const Links: TOC<{ Args: FolderListSignature['Args'] & { kind: Mailbox['kind']; label: string } }> =
  <template>
    <ul aria-label={{@label}} class="m-0 flex list-none flex-col gap-1 p-0">
      {{#each (ofKind @kind) as |mailbox|}}
        <li>
          <a
            href="#"
            aria-current={{current mailbox.id @current}}
            class="flex min-h-9 items-center gap-2 rounded-md px-3 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent aria-[current=page]:font-medium max-md:min-h-11"
            {{on "click" (fn @onMailbox mailbox.id)}}
          >
            <Icon @icon={{mailbox.icon}} class="size-4" />
            <span class="flex-1" data-title>{{mailbox.title}}</span>
            {{#let (@unreadIn mailbox.id) as |unread|}}
              {{#if unread}}
                <span class="text-xs tabular-nums">
                  {{unread}}
                  <span class="sr-only">unread</span>
                </span>
              {{/if}}
            {{/let}}
          </a>
        </li>
      {{/each}}
    </ul>
  </template>

/** The first column: the folders with their unread counts, and the labels. */
const FolderList: TOC<FolderListSignature> = <template>
  <nav aria-label="Mailboxes" class="flex flex-col gap-4 p-2">
    <Links
      @kind="folder"
      @label="Folders"
      @current={{@current}}
      @unreadIn={{@unreadIn}}
      @onMailbox={{@onMailbox}}
    />
    <div>
      <h2 class="m-0 px-3 pb-1 text-xs font-medium">Labels</h2>
      <Links
        @kind="label"
        @label="Labels"
        @current={{@current}}
        @unreadIn={{@unreadIn}}
        @onMailbox={{@onMailbox}}
      />
    </div>
  </nav>
</template>

export default FolderList
