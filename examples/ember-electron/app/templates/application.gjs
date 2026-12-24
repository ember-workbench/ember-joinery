import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  Button,
  Inspector,
  SplitView,
  StatusBar,
  TitleBar,
  WindowFrame,
} from '@ember-joinery/ember'
import { hostPlatform, shellFor } from '../platform'

const FOLDERS = ['All', 'Work', 'Home']

const NOTES = [
  {
    id: 'launch',
    folder: 'Work',
    title: 'Launch plan',
    body: 'The launch is on Tuesday. Tell the team if the date is a problem.',
    words: 13,
  },
  {
    id: 'invoice',
    folder: 'Work',
    title: 'Invoice 1042',
    body: 'The invoice for March is ready. Payment is due in 30 days.',
    words: 12,
  },
  {
    id: 'garden',
    folder: 'Home',
    title: 'Garden',
    body: 'Put the tomatoes in the ground after the last frost.',
    words: 10,
  },
]

const isSame = (a, b) => a === b

export default class Application extends Component {
  platform = hostPlatform()
  shell = shellFor(this.platform)

  @tracked folder = 'All'
  @tracked note = NOTES[0]

  constructor(owner, args) {
    super(owner, args)
    // `native` makes the page clear below the sidebar, so the window's material shows there.
    document.documentElement.dataset.jnMaterial = this.shell.material
  }

  get notes() {
    return this.folder === 'All' ? NOTES : NOTES.filter(note => note.folder === this.folder)
  }

  pick = folder => {
    this.folder = folder
    this.note = this.notes[0]
  }

  open = (showColumn, note) => {
    this.note = note
    // A narrow window shows one column at a time.
    showColumn('detail')
  }

  <template>
    <WindowFrame
      @fill={{true}}
      @fullHeightSidebar={{true}}
      @titleId="window-title"
      @name="window"
      as |frame|
    >
      <frame.Sidebar class="w-52">
        {{!
          The sidebar is as tall as the window, so the macOS window controls are above it. This
          bar keeps room for them, and the user moves the window with it.
        }}
        <TitleBar
          @name="sidebar"
          @variant="unified-compact"
          @controls={{this.shell.controls}}
          @scrollEdge="none"
        />
        <nav aria-label="Folders" class="flex flex-col gap-1 p-2">
          {{#each FOLDERS as |folder|}}
            <Button
              @variant={{if (isSame folder this.folder) "secondary" "ghost"}}
              @size="sm"
              class="justify-start"
              aria-current={{if (isSame folder this.folder) "true"}}
              {{on "click" (fn this.pick folder)}}
            >{{folder}}</Button>
          {{/each}}
        </nav>
      </frame.Sidebar>
      <frame.TitleBar>
        <TitleBar @name="main" @variant="unified-compact" as |bar|>
          <bar.Title id="window-title">Notes</bar.Title>
        </TitleBar>
      </frame.TitleBar>
      {{! The frame is clear with native vibrancy, so the body has the page's colour. }}
      <frame.Body class="bg-background">
        <Inspector @name="details" as |inspector|>
          <inspector.Content>
            {{! The folders and the inspector take room, so the columns stay side by side longer. }}
            <SplitView @name="notes" @compactBreakpoint={{600}} as |view|>
              <view.Sidebar @label="Note list">
                <ul class="flex flex-col">
                  {{#each this.notes as |note|}}
                    <li class="border-b border-border">
                      <button
                        type="button"
                        class="flex w-full flex-col gap-0.5 p-3 text-start text-sm hover:bg-accent aria-[current=true]:bg-accent"
                        aria-current={{if (isSame note this.note) "true"}}
                        {{on "click" (fn this.open view.showColumn note)}}
                      >
                        <span class="font-medium">{{note.title}}</span>
                        <span>{{note.folder}}</span>
                      </button>
                    </li>
                  {{/each}}
                </ul>
              </view.Sidebar>
              <view.Detail @label="Note">
                <div class="flex items-center gap-2 border-b border-border p-2">
                  <view.SidebarToggle />
                  <view.BackButton />
                  <h2 class="flex-1 text-sm font-semibold">{{this.note.title}}</h2>
                  <inspector.Trigger />
                </div>
                <p class="p-4 text-sm">{{this.note.body}}</p>
              </view.Detail>
            </SplitView>
          </inspector.Content>
          <inspector.Pane @label="Details" as |pane|>
            <pane.Header><pane.Title>Details</pane.Title></pane.Header>
            <pane.Body>
              <dl class="grid grid-cols-2 gap-2 text-sm">
                <dt>Folder</dt>
                <dd>{{this.note.folder}}</dd>
                <dt>Words</dt>
                <dd>{{this.note.words}}</dd>
              </dl>
            </pane.Body>
          </inspector.Pane>
        </Inspector>
      </frame.Body>
      <frame.StatusBar>
        <StatusBar @name="status" as |bar|>
          <bar.Leading><bar.Item>{{this.notes.length}} notes</bar.Item></bar.Leading>
          <bar.Trailing><bar.Item>Host: {{this.platform}}</bar.Item></bar.Trailing>
        </StatusBar>
      </frame.StatusBar>
    </WindowFrame>
  </template>
}
