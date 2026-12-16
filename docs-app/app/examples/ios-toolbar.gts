import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import {
  AppShell,
  Button,
  NavigationBar,
  NavigationBarLargeTitle,
  NavigationStack,
  ShellToolbarItems,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import BottomBar, { MessageActions } from './ios-toolbar/bottom-bar.gts'
import InboxList from './ios-toolbar/inbox-list.gts'
import MessageView from './ios-toolbar/message-view.gts'
import { MESSAGES, type Message } from './ios-toolbar/data.ts'

/**
 * A mail app with a toolbar at the bottom: a navigation bar at the top, the content, and the
 * shell's footer with a toolbar. It is the layout of a phone at each width: on a wide window it
 * is a centred column. The content scrolls under the two bars.
 */
const both = (a: unknown, b: unknown): boolean => Boolean(a && b)

export default class IosToolbar extends Component {
  @tracked messages = MESSAGES

  /** The message that shows. An app with a router has a nested route instead. */
  @tracked message: Message | undefined

  @tracked query = ''
  @tracked unreadOnly = false

  /** The shell's `<main>`, which scrolls. */
  main: HTMLElement | undefined

  keepMain = part<HTMLElement>(() => ({
    element: element => {
      this.main = element
      return () => (this.main = undefined)
    },
  }))

  get depth(): number {
    return this.message ? 1 : 0
  }

  /** The messages of the list: those that the filter and the search field leave. */
  get shown(): Message[] {
    const text = this.query.trim().toLowerCase()
    return this.messages.filter(
      message =>
        (!this.unreadOnly || message.unread) &&
        (!text || `${message.from} ${message.subject}`.toLowerCase().includes(text)),
    )
  }

  /** A new screen starts at its top, and focus goes to the content: its control went. */
  arrive(): void {
    this.main?.scrollTo(0, 0)
    this.main?.focus()
  }

  open = (message: Message, event: Event): void => {
    event.preventDefault()
    this.message = message
    this.arrive()
  }

  back = (): void => {
    this.message = undefined
    this.arrive()
  }

  /** Archive and Delete: the message leaves the inbox, and the list returns. */
  remove = (): void => {
    this.messages = this.messages.filter(message => message !== this.message)
    this.back()
  }

  setQuery = (query: string): void => {
    this.query = query
  }

  toggleUnread = (): void => {
    this.unreadOnly = !this.unreadOnly
  }

  <template>
    <AppShell
      @fullscreen={{true}}
      class="mx-auto max-w-[30rem] border-border min-[30rem]:border-x"
      as |shell|
    >
      <shell.Main {{this.keepMain}}>
        <NavigationStack
          @depth={{this.depth}}
          @onBack={{this.back}}
          @edgeSwipe={{false}}
          as |stack|
        >
          <NavigationBar @largeTitle={{if this.message false true}} as |bar|>
            <bar.Leading>
              <stack.BackButton @label="Inbox" class="h-11" />
            </bar.Leading>
            <bar.Title>{{if this.message this.message.from "Inbox"}}</bar.Title>
            {{#unless this.message}}
              <bar.Trailing>
                <ShellToolbarItems>
                  <Button @variant="ghost" @size="sm" class="h-11">Select</Button>
                </ShellToolbarItems>
              </bar.Trailing>
            {{/unless}}
          </NavigationBar>
          {{#unless this.message}}
            <NavigationBarLargeTitle>Inbox</NavigationBarLargeTitle>
          {{/unless}}
          {{! The bars keep clear of the top and bottom insets. The content, of the sides. }}
          <div class="pr-[var(--jn-safe-right)] pl-[var(--jn-safe-left)]">
            {{#if this.message}}
              <MessageView @message={{this.message}} />
            {{else}}
              <InboxList @messages={{this.shown}} @onOpen={{this.open}} />
            {{/if}}
          </div>
        </NavigationStack>
      </shell.Main>
      {{!
        On the Duo outer screen, the actions go to the shell's rail. A message has only actions
        at the bottom, so its footer goes.
      }}
      {{#if (both this.message shell.hasToolbar)}}
        <ShellToolbarItems><MessageActions @onRemove={{this.remove}} /></ShellToolbarItems>
      {{else}}
        <shell.Footer @scrollEdge="soft">
          <BottomBar
            @rail={{shell.hasToolbar}}
            @reading={{if this.message true false}}
            @query={{this.query}}
            @unreadOnly={{this.unreadOnly}}
            @onQuery={{this.setQuery}}
            @onToggleUnread={{this.toggleUnread}}
            @onRemove={{this.remove}}
          />
        </shell.Footer>
      {{/if}}
    </AppShell>
  </template>
}
