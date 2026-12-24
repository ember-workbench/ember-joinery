import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { AtSign, MessagesSquare, Search, User } from 'lucide'
import {
  AppShell,
  Icon,
  NavigationBar,
  NavigationStack,
  TabBar,
  type IconNode,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import ChannelList from './web-chat/channel-list.gts'
import Conversation from './web-chat/conversation.gts'
import TabScreens from './web-chat/tab-screens.gts'
import {
  CHANNELS,
  MENTIONS,
  MESSAGES,
  USER,
  WORKSPACE,
  type Channel,
  type ChatMessage,
} from './web-chat/data.ts'

const TABS: { id: string; title: string; icon: IconNode; badge?: number }[] = [
  { id: 'chats', title: 'Chats', icon: MessagesSquare },
  { id: 'mentions', title: 'Mentions', icon: AtSign, badge: MENTIONS.length },
  { id: 'search', title: 'Search', icon: Search },
  { id: 'you', title: 'You', icon: User },
]

const is = (a: string, b: string) => a === b

/**
 * A chat workspace: the conversations in a sidebar, one conversation in the content, and its
 * details in an inspector. On a phone a tab bar holds the sections, and the Chats tab is a
 * stack: the list of conversations, then one conversation.
 */
export default class WebChat extends Component {
  /** The conversation that shows. An app with a router has routes instead. */
  @tracked channel = 'general'

  /** The messages of each conversation. A message that the user sends goes to the end. */
  @tracked messages: Record<string, ChatMessage[]> = MESSAGES

  /** Whether the window is as narrow as a phone. */
  @tracked phone = false

  /** The tab of the phone's tab bar that shows. */
  @tracked tab = 'chats'

  /** The depth of the phone's stack: 0 is a tab's first screen, 1 is a conversation. */
  @tracked depth = 0

  get currentChannel(): Channel {
    return CHANNELS.find(channel => channel.id === this.channel)!
  }

  get currentMessages(): ChatMessage[] {
    return this.messages[this.channel] ?? []
  }

  get tabTitle(): string {
    return TABS.find(tab => tab.id === this.tab)!.title
  }

  /** Shows a conversation. On a phone this pushes it on the stack. */
  showChannel = (id: string, event?: Event) => {
    event?.preventDefault()
    this.channel = id
    this.depth = 1
  }

  /** Shows a tab, at its first screen. */
  showTab = (id: string, event?: Event) => {
    event?.preventDefault()
    this.tab = id
    this.depth = 0
  }

  back = () => (this.depth = 0)

  send = (text: string) => {
    const message: ChatMessage = {
      id: `${this.channel}-${this.currentMessages.length + 1}`,
      from: USER.name,
      time: 'Now',
      text,
      mine: true,
    }
    this.messages = { ...this.messages, [this.channel]: [...this.currentMessages, message] }
  }

  /** Reads the width of the window the shell is in, and again each time it crosses 768px. */
  watchWidth = part(() => ({
    element: element => {
      const query = element.ownerDocument.defaultView?.matchMedia('(max-width: 767px)')
      if (!query) return
      const read = () => {
        if (!this.isDestroying && query.matches !== this.phone) this.phone = query.matches
      }
      // Not during this render, which has read `phone` already.
      queueMicrotask(read)
      query.addEventListener('change', read)
      return () => query.removeEventListener('change', read)
    },
  }))

  <template>
    <AppShell
      @fullscreen={{true}}
      style="--app-shell-footer-height: 3.0625rem"
      {{this.watchWidth}}
      as |shell|
    >
      {{#unless this.phone}}
        <shell.Sidebar @label="Chats" @material={{true}} class="w-64 border-e border-border">
          <p class="m-0 px-5 pt-4 pb-2 text-sm font-semibold">{{WORKSPACE}}</p>
          <ChannelList @current={{this.channel}} @onChannel={{this.showChannel}} />
        </shell.Sidebar>
      {{/unless}}
      <shell.Main>
        {{#if this.phone}}
          {{! The stack and its content have the height of the content, for the conversation. }}
          <NavigationStack
            @depth={{this.depth}}
            @onBack={{this.back}}
            @edgeSwipe={{false}}
            class="h-full [&>[data-jn-navigation-stack-content]]:h-full"
            as |stack|
          >
            {{#if this.depth}}
              <Conversation
                @channel={{this.currentChannel}}
                @messages={{this.currentMessages}}
                @onSend={{this.send}}
              >
                <:leading><stack.BackButton @label="Chats" class="min-h-11" /></:leading>
              </Conversation>
            {{else}}
              <NavigationBar as |bar|>
                <bar.Title>{{this.tabTitle}}</bar.Title>
              </NavigationBar>
              {{#if (is this.tab "chats")}}
                <nav aria-label="Chats">
                  <ChannelList @onChannel={{this.showChannel}} />
                </nav>
              {{else}}
                <TabScreens @tab={{this.tab}} />
              {{/if}}
            {{/if}}
          </NavigationStack>
        {{else}}
          <Conversation
            @channel={{this.currentChannel}}
            @messages={{this.currentMessages}}
            @onSend={{this.send}}
          />
        {{/if}}
      </shell.Main>
      {{#if this.phone}}
        <shell.Footer @material={{false}} @scrollEdge="none">
          <TabBar as |bar|>
            {{#each TABS as |tab|}}
              <bar.Item
                @href="#"
                @current={{is tab.id this.tab}}
                @badge={{tab.badge}}
                {{on "click" (fn this.showTab tab.id)}}
              >
                <Icon @icon={{tab.icon}} /><span>{{tab.title}}</span>
              </bar.Item>
            {{/each}}
          </TabBar>
        </shell.Footer>
      {{/if}}
    </AppShell>
  </template>
}
