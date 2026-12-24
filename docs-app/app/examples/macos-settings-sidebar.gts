import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronLeft, ChevronRight } from 'lucide'
import { Button, Icon, Input, SplitView, TitleBar, WindowFrame } from '@ember-joinery/ember'
import PaneList from './macos-settings-sidebar/pane-list.gts'
import SettingsForm, { type SettingsValues } from './macos-settings-sidebar/settings-form.gts'
import { PANES, type SettingsPane } from './macos-settings-sidebar/data.ts'

/**
 * The room for the window's own controls. `none`: a browser tab. `start`: a macOS Electron or
 * Tauri window with a hidden title bar. `overlay`: an installed desktop PWA.
 */
const controls: 'none' | 'start' | 'overlay' = 'none'

/**
 * A settings window with a sidebar: a list of panes that the user can search, and the form of
 * the current pane, with a history in the title bar. The window is the viewport, as in Electron.
 */
export default class MacosSettingsSidebar extends Component {
  /** The ids of the panes that the user saw, in order. An app with a router has routes instead. */
  @tracked history = ['general']

  /** The place of the current pane in the history. */
  @tracked index = 0

  /** The text of the search field. */
  @tracked query = ''

  /** The values that the user changed. An app reads and writes its settings instead. */
  @tracked values: SettingsValues = {}

  get current(): SettingsPane {
    return PANES.find(pane => pane.id === this.history[this.index])!
  }

  get panes(): SettingsPane[] {
    const query = this.query.trim().toLowerCase()
    return PANES.filter(pane => pane.title.toLowerCase().includes(query))
  }

  get canGoBack(): boolean {
    return this.index > 0
  }

  get canGoForward(): boolean {
    return this.index < this.history.length - 1
  }

  setQuery = (event: Event) => (this.query = (event.target as HTMLInputElement).value)

  /**
   * Shows a pane, and drops the history after the current pane. A link gives its click, and
   * the fragment link then goes nowhere. `show` is the split view's `showColumn`: on a phone
   * it moves the stack to the pane.
   */
  navigate = (show: (column: 'detail') => void, id: string, event: Event) => {
    event.preventDefault()
    if (id !== this.current.id) {
      this.history = [...this.history.slice(0, this.index + 1), id]
      this.index = this.history.length - 1
    }
    show('detail')
  }

  /** Moves in the history: -1 is back, 1 is forward. */
  go = (step: number) => (this.index += step)

  change = (id: string, value: boolean | string) => (this.values = { ...this.values, [id]: value })

  <template>
    <WindowFrame @fill={{true}} as |frame|>
      <frame.Body class="overflow-hidden">
        <SplitView @resizable={{false}} @cookieName={{false}} as |view|>
          <view.Sidebar @as="nav" @label="Settings" @material={{true}} @defaultWidth={{260}}>
            <div class="flex h-full flex-col">
              {{! Not a material of its own: it shows the sidebar that it is on. }}
              <TitleBar
                @name="sidebar"
                @controls={{controls}}
                @scrollEdge="none"
                data-jn-material="opaque"
                class="flex-none [--jn-material-color:transparent]"
                as |bar|
              >
                <bar.Center>
                  <Input
                    type="search"
                    aria-label="Search settings"
                    placeholder="Search"
                    value={{this.query}}
                    class="h-8 max-md:h-11"
                    {{on "input" this.setQuery}}
                  />
                </bar.Center>
              </TitleBar>
              <div class="min-h-0 flex-1 overflow-y-auto">
                <PaneList
                  @panes={{this.panes}}
                  @current={{this.current.id}}
                  @onNavigate={{fn this.navigate view.showColumn}}
                />
              </div>
            </div>
          </view.Sidebar>
          <view.Detail @as="main" @label="Pane">
            <TitleBar
              @name="main"
              @controls={{if view.isCompact controls "none"}}
              class="sticky top-0 z-10"
              as |bar|
            >
              <bar.Leading>
                <view.BackButton @label="All settings" class="size-11" />
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-label="Back"
                  data-history="back"
                  disabled={{if this.canGoBack false true}}
                  class="max-md:hidden"
                  {{on "click" (fn this.go -1)}}
                >
                  <Icon @icon={{ChevronLeft}} class="jn-rtl-flip" />
                </Button>
                <Button
                  @variant="ghost"
                  @size="icon-sm"
                  aria-label="Forward"
                  data-history="forward"
                  disabled={{if this.canGoForward false true}}
                  class="max-md:hidden"
                  {{on "click" (fn this.go 1)}}
                >
                  <Icon @icon={{ChevronRight}} class="jn-rtl-flip" />
                </Button>
              </bar.Leading>
              <bar.Title>{{this.current.title}}</bar.Title>
            </TitleBar>
            <SettingsForm
              @pane={{this.current}}
              @values={{this.values}}
              @onChange={{this.change}}
            />
          </view.Detail>
        </SplitView>
      </frame.Body>
    </WindowFrame>
  </template>
}
