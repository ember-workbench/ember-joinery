import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import {
  NavigationBar,
  SplitView,
  ToggleGroup,
  type SplitViewColumn,
  type SplitViewMode,
} from '@ember-joinery/ember'
import QueueList from './ipados-split-three/queue-list.gts'
import TicketDetail from './ipados-split-three/ticket-detail.gts'
import TicketList from './ipados-split-three/ticket-list.gts'
import { QUEUES, ticketsIn, type Queue, type Ticket } from './ipados-split-three/data.ts'

/**
 * The width in pixels that the detail needs. The sidebar (256) and the list (320) need 576, so
 * a view narrower than 1296 pixels shows its sidebar as `@mode` says. A wider view always
 * tiles its columns.
 */
const DETAIL_MIN_WIDTH = 720

type Show = (column: SplitViewColumn) => void

/**
 * A three-column split view that fills the window: the queues, the conversations of a queue,
 * and a conversation. The "Columns" control in the bar of the detail sets how the sidebar
 * shows when the view is too narrow for three columns.
 */
export default class IpadosSplitThree extends Component {
  /** How the sidebar shows in a view that is too narrow: an app picks one mode. */
  @tracked mode: SplitViewMode = 'tile'

  /** The queue and the conversation that show. An app with a router has routes for them. */
  @tracked queue: Queue = QUEUES[0]!
  @tracked ticket: Ticket | undefined = ticketsIn(QUEUES[0]!)[0]

  get tickets(): Ticket[] {
    return ticketsIn(this.queue)
  }

  /** The toggle group gives an empty value when the user presses the current item again. */
  setMode = (mode: string) => {
    if (mode) this.mode = mode as SplitViewMode
  }

  /** Shows a queue and its first conversation. A narrow view goes to the list. */
  pickQueue = (show: Show, queue: Queue, event: Event) => {
    event.preventDefault()
    this.queue = queue
    this.ticket = this.tickets[0]
    show('content')
  }

  /** Shows a conversation. A narrow view goes to the detail. */
  openTicket = (show: Show, ticket: Ticket, event: Event) => {
    event.preventDefault()
    this.ticket = ticket
    show('detail')
  }

  <template>
    <SplitView
      @mode={{this.mode}}
      @cookieName={{false}}
      @toolbar="auto"
      class="h-dvh bg-background text-foreground"
      as |view|
    >
      {{! On a screen with a rail, the sidebar toggle goes to the rail. The list bar then has none. }}
      <view.Toolbar><view.SidebarToggle @label="Toggle queues" class="size-11" /></view.Toolbar>
      <view.Sidebar @label="Queues" @as="nav" @material={{true}}>
        <QueueList @current={{this.queue}} @onPick={{fn this.pickQueue view.showColumn}} />
      </view.Sidebar>
      <view.Content @label="Conversations">
        <NavigationBar @name="conversations" as |bar|>
          <bar.Leading>
            {{#unless view.hasToolbar}}
              <view.SidebarToggle @label="Toggle queues" class="size-11" />
            {{/unless}}
            <view.BackButton @label="Queues" class="size-11" />
          </bar.Leading>
          <bar.Title @as="h2">{{this.queue.name}}</bar.Title>
        </NavigationBar>
        <TicketList
          @tickets={{this.tickets}}
          @current={{this.ticket}}
          @onOpen={{fn this.openTicket view.showColumn}}
        />
      </view.Content>
      <view.Detail @label="Conversation" @as="main" @minWidth={{DETAIL_MIN_WIDTH}}>
        <NavigationBar @name="conversation" as |bar|>
          <bar.Leading>
            <view.BackButton @label="Conversations" class="size-11" />
          </bar.Leading>
          <bar.Title>{{if this.ticket this.ticket.subject "No conversation"}}</bar.Title>
          {{! The modes are for a wide view. A compact view is always a stack. }}
          {{#unless view.isCompact}}
            <bar.Trailing>
              <ToggleGroup
                @type="single"
                @variant="outline"
                @spacing={{0}}
                @value={{this.mode}}
                @onValueChange={{this.setMode}}
                aria-label="Columns"
                as |group|
              >
                <group.Item @value="tile" class="h-11 px-3">Tile</group.Item>
                <group.Item @value="overlay" class="h-11 px-3">Overlay</group.Item>
                <group.Item @value="displace" class="h-11 px-3">Displace</group.Item>
              </ToggleGroup>
            </bar.Trailing>
          {{/unless}}
        </NavigationBar>
        <TicketDetail @ticket={{this.ticket}} />
      </view.Detail>
    </SplitView>
  </template>
}
