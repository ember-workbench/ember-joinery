import Component from '@glimmer/component'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Input, Toggle } from '@ember-joinery/ember'
import type { Message } from './data.ts'

const bool = (value: boolean) => (value ? 'true' : 'false')
const preview = (message: Message) => message.body[0]

export interface MessageListSignature {
  Args: {
    /** The messages of the mailbox that match the search and the filter. */
    messages: Message[]
    /** The message that the detail shows. */
    selected: Message | undefined
    /** Whether the list shows unread messages only. */
    unreadOnly: boolean
    isUnread: (message: Message) => boolean
    onSearch: (query: string) => void
    onUnreadOnly: (unreadOnly: boolean) => void
    /** Selects a message: the arrow keys call it. */
    onSelect: (message: Message) => void
    /** Selects a message and shows it: a click, Enter or Space calls it. */
    onOpen: (message: Message) => void
  }
  Blocks: {
    /** The controls before the search: the split view's toggle and its back button. */
    nav: []
  }
}

/**
 * The second column: a search field, an unread filter, and the messages as a listbox. The list
 * is one tab stop. The up and down arrows, Home and End move the selection.
 */
export default class MessageList extends Component<MessageListSignature> {
  /** The option in the tab order: the selected message, or the first when it is not in the list. */
  get tabStop(): Message | undefined {
    const { messages, selected } = this.args
    return selected && messages.includes(selected) ? selected : messages[0]
  }

  tabindex = (message: Message) => (message === this.tabStop ? '0' : '-1')
  isSelected = (message: Message) => message === this.args.selected

  onKeyDown = (event: KeyboardEvent) => {
    const { messages } = this.args
    const from = this.tabStop ? messages.indexOf(this.tabStop) : -1
    let to: number
    if (event.key === 'ArrowDown') to = Math.min(from + 1, messages.length - 1)
    else if (event.key === 'ArrowUp') to = Math.max(from - 1, 0)
    else if (event.key === 'Home') to = 0
    else if (event.key === 'End') to = messages.length - 1
    else if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      if (this.tabStop) this.args.onOpen(this.tabStop)
      return
    } else return
    event.preventDefault()
    const next = messages[to]
    if (!next) return
    this.args.onSelect(next)
    const list = event.currentTarget as HTMLElement
    list.querySelector<HTMLElement>(`[data-message="${next.id}"]`)?.focus()
  }

  <template>
    <div class="sticky top-0 z-10 flex items-center gap-1 border-b border-border bg-background p-2">
      {{yield to="nav"}}
      <Input
        @name="search"
        @onValueChange={{@onSearch}}
        type="search"
        aria-label="Search messages"
        placeholder="Search"
        class="min-w-0 flex-1 max-md:h-11"
      />
      <Toggle
        @name="unread"
        @variant="outline"
        @size="sm"
        @pressed={{@unreadOnly}}
        @onPressedChange={{@onUnreadOnly}}
        class="max-md:h-11"
      >Unread</Toggle>
    </div>
    {{#if @messages.length}}
      <ul
        role="listbox"
        aria-label="Messages"
        class="m-0 flex list-none flex-col p-0"
        {{on "keydown" this.onKeyDown}}
      >
        {{#each @messages key="id" as |message|}}
          <li
            role="option"
            aria-selected={{bool (this.isSelected message)}}
            {{! eslint-disable-next-line ember/template-no-positive-tabindex -- It is 0 or -1. }}
            tabindex={{this.tabindex message}}
            data-message={{message.id}}
            class="flex cursor-default flex-col gap-0.5 border-b border-border px-3 py-2 text-sm outline-none hover:bg-accent focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset aria-selected:bg-accent"
            {{on "click" (fn @onOpen message)}}
          >
            <span class="flex items-center gap-2">
              {{#if (@isUnread message)}}
                <span class="size-2 shrink-0 rounded-full bg-primary"></span>
                <span class="sr-only">Unread.</span>
              {{/if}}
              <span class="flex-1 truncate {{if (@isUnread message) 'font-semibold'}}" data-from>
                {{message.from}}
              </span>
              <span class="text-xs tabular-nums">{{message.time}}</span>
            </span>
            <span class="truncate {{if (@isUnread message) 'font-semibold'}}" data-subject>
              {{message.subject}}
            </span>
            <span class="line-clamp-1 text-xs">{{preview message}}</span>
          </li>
        {{/each}}
      </ul>
    {{else}}
      <p class="m-0 p-6 text-center text-sm text-muted-foreground">No messages here.</p>
    {{/if}}
  </template>
}
