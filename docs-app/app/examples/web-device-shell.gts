import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import {
  Calendar,
  Camera,
  ChevronRight,
  Circle,
  FileText,
  Maximize2,
  Menu,
  Mic,
  Plus,
  Search,
  Send,
  SlidersHorizontal,
  Store,
  SwitchCamera,
  User,
  X,
} from 'lucide'
import {
  AppShell,
  Button,
  Icon,
  RailAction,
  RailButton,
  RailGroup,
  RailTabs,
  ShellMenuItems,
  ShellPage,
  ShellReadout,
  ShellStack,
  ShellToolbarItems,
  type RailMenuBlockParams,
  type ShellChrome,
} from '@ember-joinery/ember'
import type { Posture } from '@ember-joinery/primitives/device-posture'
import { later } from '@ember-joinery/primitives/shell'
import FrameReport from './web-device-shell/frame-report.gts'

const TABS = [
  { value: 'posts', label: 'Posts', icon: FileText },
  { value: 'calendar', label: 'Calendar', icon: Calendar },
  { value: 'cafes', label: 'Cafes', icon: Store },
]
const STEPS = [
  { value: 'shoot', label: 'Shoot', icon: Camera, text: 'Take a photo of the cup.' },
  { value: 'talk', label: 'Talk', icon: Mic, text: 'Say how it was.' },
  { value: 'post', label: 'Post', icon: Send, text: 'Check the post, and publish it.' },
]
const PAGES = ['Posts', 'Calendar', 'Cafes', 'Comments', 'Users', 'The tour']
const POSTS = [
  'Pilot Coffee',
  'Cafe Ojo',
  'New capture',
  'Sam James',
  'Rooster',
  'Dark Horse',
  'Neo',
  'Hale',
  'Fahrenheit',
]
const CAFES = ['Pilot Coffee', 'Cafe Ojo', 'Sam James', 'Rooster', 'Dark Horse', 'Neo']
const DAYS = Array.from({ length: 31 }, (_, index) => index + 1)
/** How long the camera of the example waits for its data, in ms. */
const CAMERA_DELAY = 900
const PHOTOS = Array.from({ length: 8 }, (_, index) => index + 1)

type Surface = 'menu' | 'sheet' | 'takeOver' | 'modal'

const is = (a: string, b: string) => a === b

/** Whether the address asks for the readout of the rail: `?readout=1`. */
const readoutAsked = () => new URLSearchParams(globalThis.location?.search ?? '').has('readout')

/**
 * The padding of a page. Controls that float on the page need room at its top: with no strip,
 * and for the menu button when the phone is open. Else the page keeps the room of the scroll
 * fade, so its heading is under the fade only when it scrolls away.
 */
const roomOf = (chrome: ShellChrome, posture: Posture) =>
  chrome === 'floating' || (chrome === 'rail' && posture === 'openLandscape')
    ? 'px-4 pb-25 pt-21'
    : 'px-4 pb-25'

/** The bar of a desktop: the menu button, the tabs, then the commands and the main action at the end. */
const BAR = [
  'flex items-center gap-2.5 border-b border-border bg-background px-4 py-2.5',
  '*:data-jn-rail-tabs:order-1 *:data-jn-rail-group:order-2 *:data-jn-rail-group:ms-auto',
  '*:data-jn-rail-action:order-3',
].join(' ')

/** A row of a list that opens a page: the page comes over the list. */
const Row: TOC<{
  Args: { title: string; note: string }
  Element: HTMLButtonElement
}> = <template>
  <button
    type="button"
    class="my-3 flex w-full items-center gap-3.5 rounded-2xl border border-border bg-card p-3.5 text-start text-foreground"
    ...attributes
  >
    <span>
      <b class="block text-lg font-semibold">{{@title}}</b>
      <small class="text-muted-foreground">{{@note}}</small>
    </span>
    <Icon @icon={{ChevronRight}} class="ms-auto text-muted-foreground" />
  </button>
</template>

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
 * rail set of its own. Two of its sections have a drill-down stack: a row pushes a page.
 */
export default class WebDeviceShell extends Component {
  @tracked tab = 'posts'
  @tracked menu = false
  @tracked sheet = false
  @tracked takeOver = false
  @tracked modal = false
  /** Whether the camera has its data: until then it shows a placeholder. */
  @tracked cameraReady = false
  /** The step of the capture that shows. */
  @tracked step = 'shoot'
  /** The pages that are open over each list. An app with a router has nested routes instead. */
  @tracked post: string | undefined
  @tracked photos = false
  @tracked cafe: string | undefined

  get stepText(): string {
    return STEPS.find(step => step.value === this.step)!.text
  }

  set = (surface: Surface, open: boolean) => {
    this[surface] = open
  }

  setTab = (tab: string) => {
    this.tab = tab
  }

  /**
   * The camera opens in the task of the press, with a placeholder, and gets its content when
   * the data is there: here after a short time, in an app after a call of the server. So the
   * button goes down, and the surface grows from it at once.
   */
  openCamera = () => {
    this.cameraReady = false
    this.modal = true
    later(CAMERA_DELAY, () => (this.cameraReady = true))
  }

  setStep = (step: string) => {
    this.step = step
  }

  openPost = (post: string) => {
    this.post = post
  }

  closePost = () => {
    this.post = undefined
    this.photos = false
  }

  setPhotos = (open: boolean) => {
    this.photos = open
  }

  setCafe = (cafe: string | undefined) => {
    this.cafe = cafe
  }

  /** A row of the menu: it shows its page, when the example has one, and the menu closes. */
  go = (page: string) => {
    const tab = TABS.find(tab => tab.label === page)
    if (tab) this.tab = tab.value
    this.menu = false
  }

  <template>
    <AppShell @fullscreen={{true}} @scrollFade={{true}} @name="device-shell" as |shell|>
      {{! In the rail and on the content, the menu button is the first control. }}
      <shell.Toolbar>
        <RailButton @icon={{Menu}} @label="Menu" {{on "click" (fn this.set "menu" true)}} />
      </shell.Toolbar>

      <shell.Main>
        {{!
          On a desktop, the controls are in place: this row is then a bar over the pages. The bar
          puts the tabs first and the commands at the end.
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
              {{on "click" this.openCamera}}
            />
          </ShellToolbarItems>
        </div>

        {{!
          Each section has its stack. The stack of a section that does not show stays rendered,
          so its pages keep their scroll position. A row pushes a page: the page comes over the
          list, and the shell puts Back in the place of the menu button.
        }}
        {{#let (roomOf shell.chrome shell.posture.posture) as |room|}}
          <ShellStack @name="posts" @active={{is this.tab "posts"}}>
            <ShellPage @title="Posts" class={{room}}>
              {{#each POSTS as |post|}}
                <Row
                  @title={{post}}
                  @note="Toronto · 4 cups"
                  {{on "click" (fn this.openPost post)}}
                />
              {{/each}}
            </ShellPage>
            {{#if this.post}}
              <ShellPage @title={{this.post}} @onBack={{this.closePost}} class={{room}}>
                <div class="mb-3.5 h-50 rounded-3xl bg-muted"></div>
                <p class="mb-3.5 text-muted-foreground">Toronto · 4 cups · 2026-12-09</p>
                <Row @title="Photos" @note="6 photos" {{on "click" (fn this.setPhotos true)}} />
              </ShellPage>
              {{#if this.photos}}
                <ShellPage @title="Photos" @onBack={{fn this.setPhotos false}} class={{room}}>
                  <div class="grid grid-cols-2 gap-2.5">
                    {{#each PHOTOS as |photo|}}
                      <div
                        class="h-35 rounded-2xl bg-muted"
                        role="img"
                        aria-label="Photo {{photo}}"
                      ></div>
                    {{/each}}
                  </div>
                </ShellPage>
              {{/if}}
            {{/if}}
          </ShellStack>

          <ShellStack @name="calendar" @active={{is this.tab "calendar"}}>
            <ShellPage @title="Calendar" class={{room}}>
              <ul class="m-0 grid list-none grid-cols-7 gap-1 p-0">
                {{#each DAYS as |day|}}
                  <li
                    class="h-20 rounded-xl border border-border bg-card p-1.5 text-sm"
                  >{{day}}</li>
                {{/each}}
              </ul>
            </ShellPage>
          </ShellStack>

          <ShellStack @name="cafes" @active={{is this.tab "cafes"}}>
            <ShellPage @title="Cafes" class={{room}}>
              {{#each CAFES as |cafe|}}
                <Row @title={{cafe}} @note="3 posts" {{on "click" (fn this.setCafe cafe)}} />
              {{/each}}
            </ShellPage>
            {{#if this.cafe}}
              <ShellPage @title={{this.cafe}} @onBack={{fn this.setCafe undefined}} class={{room}}>
                <p class="text-muted-foreground">Toronto · 3 posts</p>
              </ShellPage>
            {{/if}}
          </ShellStack>
        {{/let}}
        {{! With frames=1 in the address, the page shows the frame times of each tap. }}
        <FrameReport />
        {{! With readout=1 in the address, one line at the end of the page says what the rail holds. }}
        {{#if (readoutAsked)}}
          <ShellReadout class="fixed inset-x-0 bottom-0 z-50 bg-background" />
        {{/if}}
      </shell.Main>

      {{!
        The menu. Closed with a rail, it is the whole page, and the rail shows its set. Its
        content is the navigation, so it stays rendered while it is closed (forceMount): the tap
        that opens it only changes attributes, and its motion starts in the same frame.
      }}
      <shell.Menu
        @name="menu"
        @label="Studio"
        @forceMount={{true}}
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
          <RailAction @icon={{Camera}} @label="Camera" {{on "click" this.openCamera}} />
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
      {{! Its content is text, so it stays rendered too. Not so for a modal with a live camera. }}
      <shell.Modal
        @name="camera"
        @label="Camera"
        @forceMount={{true}}
        @open={{this.modal}}
        @onOpenChange={{fn this.set "modal"}}
      >
        <:rail as |modal|>
          <RailButton @icon={{X}} @label="Close" {{on "click" modal.close}} />
          <RailGroup @name="lens" @label="Lens" as |group|>
            <group.Button @icon={{SwitchCamera}} @label="Flip" />
            <group.Menu @label="More" as |menu|><MoreRows @menu={{menu}} /></group.Menu>
          </RailGroup>
          {{! The steps of the flow are tabs of the rail: the content shows the step. }}
          <RailTabs
            @name="steps"
            @label="Steps"
            @value={{this.step}}
            @onValueChange={{this.setStep}}
            as |tabs|
          >
            {{#each STEPS as |step|}}
              <tabs.Tab @value={{step.value}} @icon={{step.icon}} @label={{step.label}} />
            {{/each}}
          </RailTabs>
          <RailAction @name="shutter" @icon={{Circle}} @label="Shutter" />
        </:rail>
        <:default>
          <div class="px-5 pt-21 pb-5">
            <h2 class="mb-2 text-xl font-semibold">Camera</h2>
            {{#if this.cameraReady}}
              <p>A modal with a rail set of its own. The rail shows only the commands of this modal:
                Close, its commands, its steps and its main action.</p>
              <p class="mt-3 text-muted-foreground">{{this.stepText}}</p>
            {{else}}
              {{! The surface does not wait for its data: it shows this first. }}
              <p class="text-muted-foreground" role="status">The camera starts.</p>
            {{/if}}
          </div>
        </:default>
      </shell.Modal>
    </AppShell>
  </template>
}
