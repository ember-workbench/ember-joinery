import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  AppShell,
  Icon,
  NavigationBar,
  NavigationBarLargeTitle,
  NavigationStack,
  TabBar,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import EntryDetail from './ios-tabs/entry-detail.gts'
import EntryList from './ios-tabs/entry-list.gts'
import MiniPlayer from './ios-tabs/mini-player.gts'
import SearchScreen from './ios-tabs/search-screen.gts'
import { TABS, search, type Entry, type Tab } from './ios-tabs/data.ts'

const SEARCH = 'search'

const is = (a: string, b: string): boolean => a === b

/**
 * A tab bar app: four tabs and a search, each with a stack of its own. The tab bar is a capsule
 * in the shell's footer, and the content scrolls under it. It is the layout of a phone at each
 * width: on a wide window it is a centred column.
 */
export default class IosTabs extends Component {
  /** The section that shows: the id of a tab, or `search`. An app with a router has routes. */
  @tracked section = TABS[0]!.id

  /** The entry that each section shows on its second level: each section keeps its own. */
  @tracked opened: Record<string, Entry | undefined> = {}

  @tracked query = ''
  @tracked playing = true

  /** The shell's `<main>`, which scrolls: the tab bar listens to it. */
  @tracked main: HTMLElement | undefined

  keepMain = part<HTMLElement>(() => ({
    element: element => {
      // Not during this render, which reads `main`.
      queueMicrotask(() => {
        if (!this.isDestroying) this.main = element
      })
    },
  }))

  get tab(): Tab | undefined {
    return TABS.find(tab => tab.id === this.section)
  }

  get entry(): Entry | undefined {
    return this.opened[this.section]
  }

  get depth(): number {
    return this.entry ? 1 : 0
  }

  get sectionTitle(): string {
    return this.tab?.title ?? 'Search'
  }

  get results(): Entry[] {
    return search(this.query)
  }

  /** A new screen starts at its top, and focus goes to the content: its control went. */
  arrive(): void {
    this.main?.scrollTo(0, 0)
    this.main?.focus()
  }

  /** Shows a section. The current section goes back to its first screen, as on a phone. */
  select = (id: string, event: Event): void => {
    event.preventDefault()
    if (id === this.section) {
      if (this.entry) this.back()
      return
    }
    this.section = id
    this.arrive()
  }

  open = (entry: Entry, event: Event): void => {
    event.preventDefault()
    this.opened = { ...this.opened, [this.section]: entry }
    this.arrive()
  }

  back = (): void => {
    this.opened = { ...this.opened, [this.section]: undefined }
    this.arrive()
  }

  setQuery = (query: string): void => {
    this.query = query
  }

  togglePlaying = (): void => {
    this.playing = !this.playing
  }

  <template>
    {{! 4rem is the height of a floating tab bar. }}
    <AppShell
      @fullscreen={{true}}
      class="mx-auto max-w-[30rem] border-border [--app-shell-footer-height:4rem] min-[30rem]:border-x"
      as |shell|
    >
      <shell.Main {{this.keepMain}}>
        <NavigationStack
          @depth={{this.depth}}
          @onBack={{this.back}}
          @edgeSwipe={{false}}
          as |stack|
        >
          <NavigationBar @largeTitle={{if this.entry false true}} as |bar|>
            <bar.Leading>
              <stack.BackButton @label={{this.sectionTitle}} class="h-11" />
            </bar.Leading>
            <bar.Title>{{if this.entry this.entry.title this.sectionTitle}}</bar.Title>
          </NavigationBar>
          {{#unless this.entry}}
            <NavigationBarLargeTitle>{{this.sectionTitle}}</NavigationBarLargeTitle>
          {{/unless}}
          {{! The bottom padding is the room of the mini player, which is over the content. }}
          <div class="pr-[var(--jn-safe-right)] pb-14 pl-[var(--jn-safe-left)]">
            {{#if this.entry}}
              <EntryDetail @entry={{this.entry}} />
            {{else if this.tab}}
              <EntryList @entries={{this.tab.entries}} @onOpen={{this.open}} />
            {{else}}
              <SearchScreen
                @query={{this.query}}
                @results={{this.results}}
                @onQuery={{this.setQuery}}
                @onOpen={{this.open}}
              />
            {{/if}}
          </div>
        </NavigationStack>
      </shell.Main>
      {{! The capsule of the tab bar is the material, so the footer is not. }}
      <shell.Footer @material={{false}} @scrollEdge="none">
        <TabBar
          @variant="floating"
          @minimizeOnScroll={{true}}
          @scrollElement={{this.main}}
          as |bar|
        >
          <bar.Accessory>
            <MiniPlayer @playing={{this.playing}} @onToggle={{this.togglePlaying}} />
          </bar.Accessory>
          {{#each TABS as |tab|}}
            <bar.Item
              @href="#"
              @current={{is tab.id this.section}}
              {{on "click" (fn this.select tab.id)}}
            >
              <Icon @icon={{tab.icon}} /><span>{{tab.title}}</span>
            </bar.Item>
          {{/each}}
          <bar.Search @current={{is SEARCH this.section}} {{on "click" (fn this.select SEARCH)}} />
        </TabBar>
      </shell.Footer>
    </AppShell>
  </template>
}
