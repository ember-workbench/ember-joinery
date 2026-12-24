import Component from '@glimmer/component'
import { concat, fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { MailX } from 'lucide'
import { Empty, Icon } from '@ember-joinery/ember'
import type { Message } from './data.ts'

const is = (a: string, b: string | undefined) => a === b

const first = (lines: string[]) => lines[0]

interface MessageListSignature {
  Args: {
    messages: Message[]
    /** The id of the selected message. */
    selected: string | undefined
    /** Called with the id of the message that the user selects. */
    onSelect: (id: string) => void
    /** Called when the user opens the selected message: a click, or Enter. */
    onOpen: () => void
  }
}

/**
 * The content list: a listbox with one tab stop. The up and down arrows, Home and End move the
 * selection, and Enter opens the selected message. `aria-activedescendant` names the selected
 * option, so focus stays on the list.
 */
export default class MessageList extends Component<MessageListSignature> {
  keydown = (event: KeyboardEvent) => {
    const { messages, selected } = this.args
    if (event.key === 'Enter') return this.args.onOpen()
    const index = messages.findIndex(message => message.id === selected)
    const targets: Record<string, number> = {
      ArrowDown: index + 1,
      ArrowUp: index - 1,
      Home: 0,
      End: messages.length - 1,
    }
    const target = targets[event.key]
    if (target === undefined) return
    event.preventDefault()
    const next = messages[Math.min(Math.max(target, 0), messages.length - 1)]
    if (!next) return
    this.args.onSelect(next.id)
    // After the render: keep the selected message in view.
    const list = event.currentTarget as HTMLElement
    requestAnimationFrame(() =>
      list.querySelector('[aria-selected="true"]')?.scrollIntoView({ block: 'nearest' }),
    )
  }

  pick = (id: string) => {
    this.args.onSelect(id)
    this.args.onOpen()
  }

  <template>
    {{#if @messages.length}}
      <ul
        role="listbox"
        tabindex="0"
        aria-label="Messages"
        aria-activedescendant={{if @selected (concat "macos-three-pane-message-" @selected)}}
        class="m-0 list-none p-0 outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"
        {{on "keydown" this.keydown}}
      >
        {{#each @messages key="id" as |message|}}
          <li
            role="option"
            id="macos-three-pane-message-{{message.id}}"
            aria-selected={{if (is message.id @selected) "true" "false"}}
            class="group flex cursor-default flex-col gap-0.5 border-b px-3 py-2.5 text-sm aria-selected:bg-accent aria-selected:text-accent-foreground border-border"
            {{on "click" (fn this.pick message.id)}}
          >
            <span class="flex items-baseline justify-between gap-2">
              <span class="truncate font-medium">{{message.from}}</span>
              <span
                class="shrink-0 text-xs text-muted-foreground group-aria-selected:text-accent-foreground"
              >{{message.date}}</span>
            </span>
            <span data-subject class="truncate">{{message.subject}}</span>
            <span
              class="line-clamp-2 text-xs text-muted-foreground group-aria-selected:text-accent-foreground"
            >{{first message.body}}</span>
          </li>
        {{/each}}
      </ul>
    {{else}}
      <Empty as |e|>
        <e.Header>
          <e.Media @variant="icon">
            <Icon @icon={{MailX}} />
          </e.Media>
          <e.Title>No messages</e.Title>
          <e.Description>No message is here, or none matches the search.</e.Description>
        </e.Header>
      </Empty>
    {{/if}}
  </template>
}
