import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import {
  Calendar,
  Camera,
  Circle,
  FileText,
  Maximize2,
  Menu,
  Plus,
  Search,
  SlidersHorizontal,
  Store,
  SwitchCamera,
  User,
  X,
} from 'lucide'
import {
  AppShell,
  Button,
  RailAction,
  RailButton,
  RailGroup,
  RailTabs,
  ShellMenuItems,
  ShellToolbarItems,
  type RailMenuBlockParams,
  type ShellChrome,
} from '@ember-joinery/ember'
import type { Posture } from '@ember-joinery/primitives/device-posture'

const TABS = [
  { value: 'posts', label: 'Posts', icon: FileText },
  { value: 'calendar', label: 'Calendar', icon: Calendar },
  { value: 'cafes', label: 'Cafes', icon: Store },
]
const PAGES = ['Posts', 'Calendar', 'Cafes', 'Comments', 'Users', 'The tour']
const POSTS = Array.from({ length: 30 }, (_, index) => index + 1)

type Surface = 'menu' | 'sheet' | 'takeOver' | 'modal'

const is = (a: string, b: string) => a === b

/**
 * The room at the top of the page. A bar is in the page, so it needs none. Controls that float
 * on the page need the most. With the rail in the strip and the phone closed, nothing floats.
 */
const roomOf = (chrome: ShellChrome, posture: Posture) =>
  chrome === 'bar' ? 'pt-0' : chrome === 'rail' && posture !== 'openLandscape' ? 'pt-4' : 'pt-21'

/** The bar of a desktop: the menu button, the tabs, then the commands and the main action at the end. */
const BAR = [
  'sticky top-0 z-2 -mx-4 mb-4 flex items-center gap-2.5 border-b border-border bg-background px-4 py-2.5',
  '*:data-jn-rail-tabs:order-1 *:data-jn-rail-group:order-2 *:data-jn-rail-group:ms-auto',
  '*:data-jn-rail-action:order-3',
].join(' ')

/** The rows of a context menu. The menu puts the other commands of its group before them. */
const MoreRows: TOC<{ Args: { menu: RailMenuBlockParams } }> = <template>
  <@menu.Item>Pin</@menu.Item>
  <@menu.Separator />
  <@menu.Item>Find</@menu.Item>
  <@menu.Item>Share</@menu.Item>
  <@menu.Item>Rename</@menu.Item>
  <@menu.Separator />
  <@menu.Item @variant="destructive">Delete</@menu.Item>
</template>

/**
 * The shell of a device: one set of controls that is a rail in the system strip (the installed
 * app on the iPhone Duo), floats on the content (a phone with no strip), or is a bar (a
 * desktop). It has one surface of each kind: the menu, a sheet, a take-over and a modal with a
 * rail set of its own.
 */
export default class WebDeviceShell extends Component {
  @tracked tab = 'posts'
  @tracked menu = false
  @tracked sheet = false
  @tracked takeOver = false
  @tracked modal = false

  get title(): string {
    return TABS.find(tab => tab.value === this.tab)!.label
  }

  set = (surface: Surface, open: boolean) => {
    this[surface] = open
  }

  setTab = (tab: string) => {
    this.tab = tab
  }

  /** A row of the menu: it shows its page, when the example has one, and the menu closes. */
  go = (page: string) => {
    const tab = TABS.find(tab => tab.label === page)
    if (tab) this.tab = tab.value
    this.menu = false
  }

  <template>
    <AppShell @fullscreen={{true}} @name="device-shell" as |shell|>
      {{! In the rail and on the content, the menu button is the first control. }}
      <shell.Toolbar>
        <RailButton @icon={{Menu}} @label="Menu" {{on "click" (fn this.set "menu" true)}} />
      </shell.Toolbar>

      <shell.Main class="px-4 pb-25 {{roomOf shell.chrome shell.posture.posture}}">
        {{!
          On a desktop, the controls are in place: this row is then a bar at the top of the page.
          The bar puts the tabs first and the commands at the end.
        }}
        <div class={{if (is shell.chrome "bar") BAR "contents"}}>
          {{#if (is shell.chrome "bar")}}
            <RailButton @icon={{Menu}} @label="Menu" {{on "click" (fn this.set "menu" true)}} />
          {{/if}}
          {{!
            The page writes its controls one time. The order is the order of the rail: the
            commands directly under the menu button, then the tabs and the main action at the end.
          }}
          <ShellToolbarItems>
            <RailGroup @name="post" @label="Post" as |group|>
              <group.Button
                @icon={{Plus}}
                @label="New post"
                {{on "click" (fn this.set "sheet" true)}}
              />
              <group.Button
                @icon={{Maximize2}}
                @label="Preview"
                {{on "click" (fn this.set "takeOver" true)}}
              />
              <group.Menu @label="More" as |menu|><MoreRows @menu={{menu}} /></group.Menu>
            </RailGroup>
            <RailTabs
              @name="sections"
              @label="Sections"
              @value={{this.tab}}
              @onValueChange={{this.setTab}}
              as |tabs|
            >
              {{#each TABS as |tab|}}
                <tabs.Tab @value={{tab.value}} @icon={{tab.icon}} @label={{tab.label}} />
              {{/each}}
            </RailTabs>
            <RailAction
              @name="camera"
              @icon={{Camera}}
              @label="Camera"
              {{on "click" (fn this.set "modal" true)}}
            />
          </ShellToolbarItems>
        </div>

        <h1 class="mb-2 text-xl font-semibold">{{this.title}}</h1>
        <ul class="m-0 list-none p-0">
          {{#each POSTS as |post|}}
            <li class="my-3 rounded-2xl border border-border bg-card p-3.5">
              Post
              {{post}}
              <small class="block text-muted-foreground">Scroll the page. The rail stays in its
                place.</small>
            </li>
          {{/each}}
        </ul>
      </shell.Main>

      {{! The menu. Closed with a rail, it is the whole page, and the rail shows its set. }}
      <shell.Menu
        @name="menu"
        @label="Studio"
        @open={{this.menu}}
        @onOpenChange={{fn this.set "menu"}}
        as |menu|
      >
        {{! The menu button and the main action are in the same place as in the set of the page. }}
        <ShellMenuItems>
          <RailButton @icon={{Menu}} @label="Menu" {{on "click" menu.close}} />
          <RailButton @icon={{SlidersHorizontal}} @label="Settings" />
          <RailButton @icon={{User}} @label="Account" @push={{true}} />
          <RailButton @icon={{Search}} @label="Search" />
          <RailAction @icon={{Camera}} @label="Camera" {{on "click" (fn this.set "modal" true)}} />
        </ShellMenuItems>
        <nav class="relative px-3 py-7" aria-label="Studio">
          {{#unless menu.hasRailSet}}
            {{! No rail set: the menu is a column, with a button of its own to close it. }}
            <div class="absolute top-4 right-4">
              <RailButton
                data-jn-material="glass"
                @icon={{X}}
                @label="Close"
                {{on "click" menu.close}}
              />
            </div>
          {{/unless}}
          <h2 class="mb-2 px-3.5 text-lg font-semibold">Studio</h2>
          {{#each PAGES as |page|}}
            <Button
              @variant="ghost"
              class="h-12 w-full justify-start px-3.5 text-lg font-normal"
              {{on "click" (fn this.go page)}}
            >{{page}}</Button>
          {{/each}}
        </nav>
      </shell.Menu>

      {{! A sheet covers the page only. The rail stays, and it works. }}
      <shell.Sheet
        @name="new-post"
        @label="New post"
        @open={{this.sheet}}
        @onOpenChange={{fn this.set "sheet"}}
        as |sheet|
      >
        <div class="relative px-5 pt-7 pb-5">
          <span
            class="absolute top-2 left-1/2 -ml-4.5 h-1.25 w-9 rounded-full bg-foreground/30"
            aria-hidden="true"
          ></span>
          <div class="absolute top-4 right-4">
            <RailButton
              data-jn-material="glass"
              @icon={{X}}
              @label="Close"
              {{on "click" sheet.close}}
            />
          </div>
          <h2 class="mb-2 text-xl font-semibold">New post</h2>
          <p>A sheet covers the page only. The rail stays in its place, and it works. Press Close,
            or press outside the sheet.</p>
        </div>
      </shell.Sheet>

      {{! A take-over is the whole screen. It has no rail, so it has its own button to close it. }}
      <shell.TakeOver
        @name="preview"
        @label="Preview"
        @open={{this.takeOver}}
        @onOpenChange={{fn this.set "takeOver"}}
        as |takeOver|
      >
        <div class="relative h-full px-5 pt-21 pb-5">
          <div class="absolute top-6 left-5">
            <RailButton
              data-jn-material="glass"
              @icon={{X}}
              @label="Close"
              {{on "click" takeOver.close}}
            />
          </div>
          <h2 class="mb-2 text-xl font-semibold">Preview</h2>
          <p>A take-over is the whole screen, with no rail. This text stays in the width of the
            page, so no line goes under the clock.</p>
        </div>
      </shell.TakeOver>

      {{! A modal is the whole screen, and the rail shows the set of the modal. }}
      <shell.Modal
        @name="camera"
        @label="Camera"
        @open={{this.modal}}
        @onOpenChange={{fn this.set "modal"}}
      >
        <:rail as |modal|>
          <RailButton @icon={{X}} @label="Close" {{on "click" modal.close}} />
          <RailGroup @name="lens" @label="Lens" as |group|>
            <group.Button @icon={{SwitchCamera}} @label="Flip" />
            <group.Menu @label="More" as |menu|><MoreRows @menu={{menu}} /></group.Menu>
          </RailGroup>
          <RailAction @name="shutter" @icon={{Circle}} @label="Shutter" />
        </:rail>
        <:default>
          <div class="px-5 pt-21 pb-5">
            <h2 class="mb-2 text-xl font-semibold">Camera</h2>
            <p>A modal with a rail set of its own. The rail shows only the commands of this modal:
              Close, its commands, and its main action.</p>
          </div>
        </:default>
      </shell.Modal>
    </AppShell>
  </template>
}
