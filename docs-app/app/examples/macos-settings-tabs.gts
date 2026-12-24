import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Icon, Tabs, TitleBar, WindowFrame } from '@ember-joinery/ember'
import AccountsPane from './macos-settings-tabs/accounts-pane.gts'
import AdvancedPane from './macos-settings-tabs/advanced-pane.gts'
import AppearancePane from './macos-settings-tabs/appearance-pane.gts'
import GeneralPane from './macos-settings-tabs/general-pane.gts'
import { PANES, type Pane } from './macos-settings-tabs/data.ts'

/**
 * The room for the window's own controls. `none`: a browser tab. `start`: a macOS Electron or
 * Tauri window with a hidden title bar. `overlay`: an installed desktop PWA.
 */
const controls: 'none' | 'start' | 'overlay' = 'none'

/**
 * A settings window with toolbar tabs. `Tabs` goes round the `WindowFrame`, so its list can be
 * in the title bar and its panels in the body. The window is in the middle of a backdrop, and
 * it fills the screen of a phone.
 */
export default class MacosSettingsTabs extends Component {
  /**
   * The id of the pane that shows. The window opens on this pane again while the component
   * lives. An app keeps it in a service or in `localStorage`, or has a route for each pane.
   */
  @tracked pane = 'general'

  get current(): Pane {
    return PANES.find(pane => pane.id === this.pane)!
  }

  show = (pane: string) => (this.pane = pane)

  <template>
    <div data-backdrop class="flex min-h-dvh items-start justify-center bg-muted md:p-12">
      <Tabs
        @value={{this.pane}}
        @onValueChange={{this.show}}
        class="w-full md:max-w-[40rem]"
        as |tabs|
      >
        <WindowFrame
          @variant="settings"
          class="[--window-frame-width:100%] max-md:min-h-dvh max-md:rounded-none max-md:border-0 max-md:shadow-none"
          as |frame|
        >
          <frame.TitleBar>
            <TitleBar @variant="expanded" @controls={{controls}} as |bar|>
              <bar.Title>{{this.current.title}}</bar.Title>
              <bar.Toolbar data-no-drag class="justify-center">
                <tabs.List aria-label="Settings" class="h-auto bg-transparent">
                  {{#each PANES key="id" as |pane|}}
                    <tabs.Trigger
                      @value={{pane.id}}
                      class="h-auto min-w-18 flex-col gap-1 px-3 py-1.5 text-xs"
                    >
                      <Icon @icon={{pane.icon}} class="size-5" />
                      <span>{{pane.title}}</span>
                    </tabs.Trigger>
                  {{/each}}
                </tabs.List>
              </bar.Toolbar>
            </TitleBar>
          </frame.TitleBar>
          <frame.Body>
            <main class="p-4 md:p-6">
              <tabs.Content @value="general"><GeneralPane /></tabs.Content>
              <tabs.Content @value="appearance"><AppearancePane /></tabs.Content>
              <tabs.Content @value="accounts"><AccountsPane /></tabs.Content>
              <tabs.Content @value="advanced"><AdvancedPane /></tabs.Content>
            </main>
          </frame.Body>
        </WindowFrame>
      </Tabs>
    </div>
  </template>
}
