import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Archive, PanelLeft, Reply, SquarePen, Trash2 } from 'lucide'
import {
  Button,
  Icon,
  Input,
  ShellToolbarItems,
  SplitView,
  TitleBar,
  Toolbar,
  WindowFrame,
} from '@ember-joinery/ember'
import MailboxList from './macos-three-pane/mailbox-list.gts'
import MessageList from './macos-three-pane/message-list.gts'
import MessageView from './macos-three-pane/message-view.gts'
import { MAILBOXES, MESSAGES, type Message } from './macos-three-pane/data.ts'

/**
 * The room for the window's own controls. `none`: a browser tab. `start`: a macOS Electron or
 * Tauri window with a hidden title bar. `overlay`: an installed desktop PWA.
 */
const controls: 'none' | 'start' | 'overlay' = 'none'

type Visibility = 'all' | 'double-column' | 'detail-only'

const isAll = (visibility: Visibility) => visibility === 'all'

const count = (messages: Message[]) =>
  messages.length === 1 ? '1 message' : `${messages.length} messages`

/**
 * Sidebar, content list and detail: mailboxes, messages and a message, below one title bar
 * that is across the window. The window is the viewport, as in Electron.
 */
export default class MacosThreePane extends Component {
  /** The id of the mailbox that shows. An app with a router has a route for each mailbox. */
  @tracked mailbox = 'inbox'

  @tracked messages = MESSAGES

  /** The id of the selected message. */
  @tracked selected: string | undefined = 'm1'

  /** The text of the search field. */
  @tracked query = ''

  /** The columns that a wide window shows. The button in the title bar changes it. */
  @tracked visibility: Visibility = 'all'

  get title(): string {
    return MAILBOXES.find(mailbox => mailbox.id === this.mailbox)!.title
  }

  /** The messages of the mailbox that match the search. */
  get listed(): Message[] {
    const { mailbox } = this
    const query = this.query.trim().toLowerCase()
    return this.messages
      .filter(message => (mailbox === 'flagged' ? message.flagged : message.mailbox === mailbox))
      .filter(message => `${message.subject} ${message.from}`.toLowerCase().includes(query))
  }

  get message(): Message | undefined {
    return this.listed.find(message => message.id === this.selected)
  }

  setQuery = (event: Event) => (this.query = (event.target as HTMLInputElement).value)

  setVisibility = (visibility: Visibility) => (this.visibility = visibility)

  toggleSidebar = () => (this.visibility = this.visibility === 'all' ? 'double-column' : 'all')

  select = (id: string) => (this.selected = id)

  /**
   * Shows a mailbox. A link gives its click, and the fragment link then goes nowhere. `show`
   * is the split view's `showColumn`: on a phone it moves the stack to the messages.
   */
  navigate = (show: (column: 'content') => void, id: string, event: Event) => {
    event.preventDefault()
    this.mailbox = id
    this.selected = this.listed[0]?.id
    show('content')
  }

  /** Moves the selected message to a mailbox, and selects the message that takes its place. */
  move = (mailbox: string) => {
    const { listed, selected } = this
    const index = listed.findIndex(message => message.id === selected)
    if (index < 0) return
    this.messages = this.messages.map(message =>
      message.id === selected ? { ...message, mailbox, flagged: false } : message,
    )
    this.selected = (listed[index + 1] ?? listed[index - 1])?.id
  }

  <template>
    <WindowFrame @fill={{true}} as |frame|>
      {{! On the iPhone Duo outer screen, the window has a rail. The sidebar button and the
           message toolbar go there, and the toolbar then stands on end. }}
      <frame.Toolbar>
        <Button
          @variant="ghost"
          @size="icon-sm"
          aria-label="Toggle sidebar"
          aria-expanded={{if (isAll this.visibility) "true" "false"}}
          {{on "click" this.toggleSidebar}}
        >
          <Icon @icon={{PanelLeft}} class="jn-rtl-flip" />
        </Button>
      </frame.Toolbar>
      <frame.TitleBar>
        <TitleBar @controls={{controls}} as |bar|>
          {{#unless frame.hasToolbar}}
            <bar.Leading class="max-md:hidden">
              <Button
                @variant="ghost"
                @size="icon-sm"
                aria-label="Toggle sidebar"
                aria-expanded={{if (isAll this.visibility) "true" "false"}}
                {{on "click" this.toggleSidebar}}
              >
                <Icon @icon={{PanelLeft}} class="jn-rtl-flip" />
              </Button>
            </bar.Leading>
          {{/unless}}
          <bar.Title @subtitle={{count this.listed}}>
            {{this.title}}
          </bar.Title>
          <bar.Center>
            <ShellToolbarItems>
              <Toolbar
                @size="sm"
                @orientation={{if frame.hasToolbar "vertical" "horizontal"}}
                aria-label="Message"
                class="max-md:h-11"
                as |t|
              >
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-label="New message"
                  class="max-md:size-11"
                  {{t.item}}
                >
                  <Icon @icon={{SquarePen}} />
                </Button>
                <t.Separator />
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-label="Reply"
                  class="max-md:size-11"
                  {{t.item}}
                >
                  <Icon @icon={{Reply}} class="jn-rtl-flip" />
                </Button>
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-label="Archive"
                  class="max-md:size-11"
                  {{t.item}}
                  {{on "click" (fn this.move "archive")}}
                >
                  <Icon @icon={{Archive}} />
                </Button>
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-label="Delete"
                  class="max-md:size-11"
                  {{t.item}}
                  {{on "click" (fn this.move "bin")}}
                >
                  <Icon @icon={{Trash2}} />
                </Button>
              </Toolbar>
            </ShellToolbarItems>
          </bar.Center>
          <bar.Trailing class="max-md:hidden">
            <Input
              type="search"
              aria-label="Search messages"
              placeholder="Search"
              value={{this.query}}
              class="h-8 w-48"
              {{on "input" this.setQuery}}
            />
          </bar.Trailing>
        </TitleBar>
      </frame.TitleBar>
      <frame.Body class="overflow-hidden">
        {{! An app removes @cookieName: the view then keeps the widths of its columns. }}
        <SplitView
          @visibility={{this.visibility}}
          @onVisibilityChange={{this.setVisibility}}
          @cookieName={{false}}
          as |view|
        >
          <view.Sidebar @as="nav" @label="Mailboxes" @material={{true}} @defaultWidth={{200}}>
            <MailboxList
              @current={{this.mailbox}}
              @onNavigate={{fn this.navigate view.showColumn}}
            />
          </view.Sidebar>
          <view.Content @label="Messages">
            {{! On a phone the search field is here, with the way back to the mailboxes. }}
            <div class="flex items-center gap-2 border-b p-2 md:hidden border-border">
              <view.BackButton class="size-11" />
              <Input
                type="search"
                aria-label="Search messages"
                placeholder="Search"
                value={{this.query}}
                class="h-11"
                {{on "input" this.setQuery}}
              />
            </div>
            <MessageList
              @messages={{this.listed}}
              @selected={{this.selected}}
              @onSelect={{this.select}}
              @onOpen={{fn view.showColumn "detail"}}
            />
          </view.Content>
          <view.Detail @as="main" @label="Message">
            <div class="flex h-full flex-col">
              <div class="flex flex-none items-center border-b p-2 md:hidden border-border">
                <view.BackButton class="size-11" />
              </div>
              <MessageView @message={{this.message}} class="min-h-0 flex-1" />
            </div>
          </view.Detail>
        </SplitView>
      </frame.Body>
    </WindowFrame>
  </template>
}
