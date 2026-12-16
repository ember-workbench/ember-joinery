import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { Mail, SquarePen } from 'lucide'
import { AppShell, Avatar, Button, Icon, ShellToolbarItems, SplitView } from '@ember-joinery/ember'
import FolderList from './web-mail/folder-list.gts'
import MessageList from './web-mail/message-list.gts'
import MessageView from './web-mail/message-view.gts'
import { MAILBOXES, MESSAGES, PRODUCT, USER, type Message } from './web-mail/data.ts'

type Show = (column: 'content' | 'detail') => void

const inMailbox = (message: Message, mailbox: string) =>
  message.folder === mailbox || message.label === mailbox

/**
 * The three-column mail layout: the mailboxes, the messages of a mailbox, and one message. Each
 * line between two columns moves. A narrow view shows one column at a time, as a stack.
 */
export default class WebMail extends Component {
  /** The mailbox that shows: a folder or a label. An app with a router has routes instead. */
  @tracked mailbox = 'inbox'

  /** The message that the detail shows. */
  @tracked selected: Message | undefined = MESSAGES[0]

  /** The text in the search field. */
  @tracked query = ''

  /** Whether the list shows unread messages only. */
  @tracked unreadOnly = false

  /** The ids of the messages that the user opened. They are not unread after that. */
  @tracked opened: string[] = [MESSAGES[0]!.id]

  get title(): string {
    return MAILBOXES.find(mailbox => mailbox.id === this.mailbox)!.title
  }

  get messages(): Message[] {
    const query = this.query.trim().toLowerCase()
    return MESSAGES.filter(
      message =>
        inMailbox(message, this.mailbox) &&
        (!this.unreadOnly || this.isUnread(message)) &&
        `${message.from} ${message.subject}`.toLowerCase().includes(query),
    )
  }

  isUnread = (message: Message) => message.unread && !this.opened.includes(message.id)

  unreadIn = (mailbox: string) =>
    MESSAGES.filter(message => inMailbox(message, mailbox) && this.isUnread(message)).length

  /** Shows a mailbox. A compact view then goes from the mailboxes to the messages. */
  showMailbox = (show: Show, id: string, event?: Event) => {
    event?.preventDefault()
    this.mailbox = id
    this.selected = this.messages[0]
    show('content')
  }

  select = (message: Message) => {
    this.selected = message
    if (!this.opened.includes(message.id)) this.opened = [...this.opened, message.id]
  }

  /** Shows a message. A compact view then goes from the messages to the message. */
  open = (show: Show, message: Message) => {
    this.select(message)
    show('detail')
  }

  search = (query: string) => (this.query = query)
  setUnreadOnly = (unreadOnly: boolean) => (this.unreadOnly = unreadOnly)

  <template>
    <AppShell @fullscreen={{true}} style="--app-shell-header-height: 3rem" as |shell|>
      <shell.Header class="gap-3 px-3">
        <span class="flex items-center gap-2 text-sm font-semibold">
          <Icon @icon={{Mail}} class="size-4" />
          {{PRODUCT}}
        </span>
        <h1 class="m-0 flex-1 truncate text-sm font-normal">{{this.title}}</h1>
        <ShellToolbarItems>
          <Button @size="sm" class="max-md:size-11 max-md:px-0">
            <Icon @icon={{SquarePen}} />
            <span class="max-md:sr-only">Compose</span>
          </Button>
        </ShellToolbarItems>
        <Avatar class="size-8" as |avatar|>
          <avatar.Fallback class="bg-primary text-xs text-primary-foreground">
            <span aria-hidden="true">{{USER.initials}}</span>
            <span class="sr-only">{{USER.name}}</span>
          </avatar.Fallback>
        </Avatar>
      </shell.Header>
      <shell.Main>
        {{! The view fills its parent, so the parent has the height of the content. }}
        <div class="h-full">
          <SplitView @name="mail" @cookieName={{false}} as |view|>
            {{!
              On a screen with a system rail, the toggle goes to the AppShell's rail, and Compose
              goes there too. The list then hides its toggle.
            }}
            <view.Toolbar><view.SidebarToggle @label="Toggle the mailboxes" /></view.Toolbar>
            <view.Sidebar @label="Mailboxes" @material={{true}} @defaultWidth={{220}}>
              <FolderList
                @current={{this.mailbox}}
                @unreadIn={{this.unreadIn}}
                @onMailbox={{fn this.showMailbox view.showColumn}}
              />
            </view.Sidebar>
            <view.Content @label="Messages" @defaultWidth={{360}}>
              <MessageList
                @messages={{this.messages}}
                @selected={{this.selected}}
                @unreadOnly={{this.unreadOnly}}
                @isUnread={{this.isUnread}}
                @onSearch={{this.search}}
                @onUnreadOnly={{this.setUnreadOnly}}
                @onSelect={{this.select}}
                @onOpen={{fn this.open view.showColumn}}
              >
                <:nav>
                  {{#unless view.hasToolbar}}
                    <view.SidebarToggle @label="Toggle the mailboxes" />
                  {{/unless}}
                  <view.BackButton @label="Mailboxes" class="max-md:size-11" />
                </:nav>
              </MessageList>
            </view.Content>
            <view.Detail @label="Message">
              {{#if this.selected}}
                <MessageView @message={{this.selected}}>
                  <:nav>
                    <view.BackButton @label="Messages" class="max-md:size-11" />
                  </:nav>
                </MessageView>
              {{else}}
                <p class="m-0 p-6 text-center text-sm text-muted-foreground">
                  No message is selected.
                </p>
              {{/if}}
            </view.Detail>
          </SplitView>
        </div>
      </shell.Main>
    </AppShell>
  </template>
}
