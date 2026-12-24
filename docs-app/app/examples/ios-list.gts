import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { RefreshCw } from 'lucide'
import {
  AppShell,
  Button,
  Icon,
  NavigationBar,
  NavigationBarLargeTitle,
  PullToRefresh,
  ShellToolbarItems,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import AllClear from './ios-list/all-clear.gts'
import NoticeSection from './ios-list/notice-section.gts'
import { INCOMING, SECTIONS, type Notice, type NoticeSection as Section } from './ios-list/data.ts'

/**
 * A plain list with pull to refresh: sections with headers that stick, and the actions of a
 * row in menus. It is the layout of a phone at each width: on a wide window it is a centred
 * column. The list scrolls under the bar.
 */
export default class IosList extends Component {
  @tracked sections: Section[] = SECTIONS

  /** How many refreshes there were: each one brings the next of `INCOMING`. */
  refreshes = 0

  /** The shell's `<main>`, which scrolls: the pull to refresh reads its position. */
  @tracked main: HTMLElement | undefined

  keepMain = part<HTMLElement>(() => ({
    element: element => {
      // Not during this render, which reads `main`.
      queueMicrotask(() => {
        if (!this.isDestroying) this.main = element
      })
    },
  }))

  /** The sections that have rows. */
  get shown(): Section[] {
    return this.sections.filter(section => section.notices.length)
  }

  /** Changes each notification with `change`. A notification it returns nothing for goes. */
  update(change: (notice: Notice) => Notice | undefined): void {
    this.sections = this.sections.map(section => ({
      ...section,
      notices: section.notices
        .map(change)
        .filter((notice): notice is Notice => notice !== undefined),
    }))
  }

  toggleRead = (target: Notice): void => {
    this.update(notice => (notice === target ? { ...notice, unread: !notice.unread } : notice))
  }

  delete = (target: Notice): void => {
    this.update(notice => (notice === target ? undefined : notice))
  }

  clear = (): void => {
    this.update(() => undefined)
  }

  // A real app gets the new data here, and returns the promise.
  reload = (): Promise<void> =>
    new Promise(resolve =>
      setTimeout(() => {
        if (!this.isDestroying) this.receive()
        resolve()
      }, 600),
    )

  /** Puts the next new notification at the top of the first section. */
  receive(): void {
    const incoming = INCOMING[this.refreshes % INCOMING.length]!
    this.refreshes += 1
    const notice = { ...incoming, id: 1000 + this.refreshes, time: 'Now', unread: true }
    const [today, ...rest] = this.sections
    this.sections = [{ ...today!, notices: [notice, ...today!.notices] }, ...rest]
  }

  <template>
    <AppShell
      @fullscreen={{true}}
      class="mx-auto max-w-[30rem] border-border min-[30rem]:border-x"
      as |shell|
    >
      <shell.Main {{this.keepMain}}>
        {{! The indicator comes out below the bar: 2.75rem is the height of the bar. }}
        <PullToRefresh
          @onRefresh={{this.reload}}
          @scrollElement={{this.main}}
          class="min-h-full [&>[data-jn-pull-to-refresh-indicator]]:top-[calc(2.75rem+var(--jn-safe-top))]"
          as |pull|
        >
          <NavigationBar @largeTitle={{true}} as |bar|>
            <bar.Leading>
              <Button
                @variant="ghost"
                @size="sm"
                class="h-11"
                disabled={{if this.shown.length false true}}
                {{on "click" this.clear}}
              >Clear</Button>
            </bar.Leading>
            <bar.Title>Notifications</bar.Title>
            <bar.Trailing>
              {{! A pull needs a touch screen. This button does the same for each user. }}
              {{! On the Duo outer screen, the action goes to the shell's rail. }}
              <ShellToolbarItems>
                <Button
                  @variant="ghost"
                  @size="icon"
                  class="size-11"
                  aria-label="Refresh"
                  disabled={{pull.isRefreshing}}
                  {{on "click" pull.refresh}}
                >
                  <Icon @icon={{RefreshCw}} />
                </Button>
              </ShellToolbarItems>
            </bar.Trailing>
          </NavigationBar>
          <NavigationBarLargeTitle>Notifications</NavigationBarLargeTitle>
          {{! The bar keeps clear of the top inset. The content keeps clear of the others. }}
          <div
            class="pr-[var(--jn-safe-right)] pb-[var(--jn-safe-bottom)] pl-[var(--jn-safe-left)]"
          >
            {{#each this.shown key="title" as |group|}}
              <NoticeSection
                @section={{group}}
                @onToggleRead={{this.toggleRead}}
                @onDelete={{this.delete}}
              />
            {{else}}
              <AllClear @refreshing={{pull.isRefreshing}} @onRefresh={{pull.refresh}} />
            {{/each}}
          </div>
        </PullToRefresh>
      </shell.Main>
    </AppShell>
  </template>
}
