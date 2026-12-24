import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Bookmark, Plus, Share } from 'lucide'
import {
  AppShell,
  Button,
  Icon,
  NavigationBar,
  NavigationBarLargeTitle,
  NavigationStack,
  ShellToolbarItems,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import TrailDetail from './ios-stack/trail-detail.gts'
import TrailList from './ios-stack/trail-list.gts'
import WaypointDetail from './ios-stack/waypoint-detail.gts'
import type { Trail, Waypoint } from './ios-stack/data.ts'

/**
 * A navigation stack of three levels: the trails, one trail, one waypoint. It is the layout of
 * a phone at each width: on a wide window it is a centred column. The content scrolls under
 * the bar, and the first screen has a large title that goes into the bar as the list scrolls.
 */
export default class IosStack extends Component {
  /** The trail and the waypoint that show. An app with a router has nested routes instead. */
  @tracked trail: Trail | undefined
  @tracked waypoint: Waypoint | undefined
  @tracked saved = false

  /** The shell's `<main>`, which scrolls. */
  main: HTMLElement | undefined

  keepMain = part<HTMLElement>(() => ({
    element: element => {
      this.main = element
      return () => (this.main = undefined)
    },
  }))

  get depth(): number {
    if (!this.trail) return 0
    return this.waypoint ? 2 : 1
  }

  get title(): string {
    return this.waypoint?.name ?? this.trail?.name ?? 'Trails'
  }

  /** The first level says where Back goes. A long name does not fit: the second says `Back`. */
  get backLabel(): string | undefined {
    return this.waypoint ? undefined : 'Trails'
  }

  /** A new screen starts at its top, and focus goes to the content: its control went. */
  arrive(): void {
    this.main?.scrollTo(0, 0)
    this.main?.focus()
  }

  openTrail = (trail: Trail, event: Event): void => {
    event.preventDefault()
    this.trail = trail
    this.saved = false
    this.arrive()
  }

  openWaypoint = (waypoint: Waypoint, event: Event): void => {
    event.preventDefault()
    this.waypoint = waypoint
    this.arrive()
  }

  back = (): void => {
    if (this.waypoint) this.waypoint = undefined
    else this.trail = undefined
    this.arrive()
  }

  toggleSaved = (): void => {
    this.saved = !this.saved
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
          <NavigationBar @largeTitle={{if this.trail false true}} as |bar|>
            <bar.Leading>
              <stack.BackButton @label={{this.backLabel}} class="h-11" />
            </bar.Leading>
            <bar.Title>{{this.title}}</bar.Title>
            <bar.Trailing>
              {{! On the Duo outer screen, the actions go to the shell's rail. }}
              <ShellToolbarItems>
                {{#if this.waypoint}}
                  {{! The third level has no actions. }}
                {{else if this.trail}}
                  <Button @variant="ghost" @size="icon" class="size-11" aria-label="Share trail">
                    <Icon @icon={{Share}} />
                  </Button>
                  <Button
                    @variant="ghost"
                    @size="icon"
                    class="size-11"
                    aria-label="Save trail"
                    aria-pressed={{if this.saved "true" "false"}}
                    {{on "click" this.toggleSaved}}
                  >
                    <Icon @icon={{Bookmark}} class={{if this.saved "fill-current"}} />
                  </Button>
                {{else}}
                  <Button @variant="ghost" @size="icon" class="size-11" aria-label="Add a trail">
                    <Icon @icon={{Plus}} />
                  </Button>
                {{/if}}
              </ShellToolbarItems>
            </bar.Trailing>
          </NavigationBar>
          {{#unless this.trail}}
            <NavigationBarLargeTitle>Trails</NavigationBarLargeTitle>
          {{/unless}}
          {{! The bar keeps clear of the top inset. The content keeps clear of the others. }}
          <div
            class="pr-[var(--jn-safe-right)] pb-[var(--jn-safe-bottom)] pl-[var(--jn-safe-left)]"
          >
            {{#if this.trail}}
              {{#if this.waypoint}}
                <WaypointDetail @trail={{this.trail}} @waypoint={{this.waypoint}} />
              {{else}}
                <TrailDetail @trail={{this.trail}} @onOpen={{this.openWaypoint}} />
              {{/if}}
            {{else}}
              <TrailList @onOpen={{this.openTrail}} />
            {{/if}}
          </div>
        </NavigationStack>
      </shell.Main>
    </AppShell>
  </template>
}
