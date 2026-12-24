import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Minus, Plus } from 'lucide'
import {
  Button,
  Icon,
  Inspector,
  StatusBar,
  Tabs,
  TitleBar,
  WindowFrame,
} from '@ember-joinery/ember'
import ArrangePanel from './macos-inspector/arrange-panel.gts'
import Canvas from './macos-inspector/canvas.gts'
import DocumentToolbar from './macos-inspector/document-toolbar.gts'
import FormatPanel from './macos-inspector/format-panel.gts'
import { TITLE, WORDS } from './macos-inspector/data.ts'

/**
 * The room for the window's own controls. `none`: a browser tab. `start`: a macOS Electron or
 * Tauri window with a hidden title bar. `overlay`: an installed desktop PWA.
 */
const controls: 'none' | 'start' | 'overlay' = 'none'

/**
 * A document window with an inspector at the end. The `Inspector` goes round the
 * `WindowFrame`, so its trigger can be in the title bar, and the pane runs the full height of
 * the window. The window is the viewport, as in Electron.
 */
export default class MacosInspector extends Component {
  /** The zoom of the canvas in percent: 50 to 200. */
  @tracked zoom = 100

  zoomBy = (step: number) => (this.zoom = Math.min(200, Math.max(50, this.zoom + step)))

  <template>
    {{! An app removes @cookieName: the inspector then keeps its open state. The pane is not in
         the frame, so the root sets the colours that the frame sets for its own content. }}
    <Inspector @cookieName={{false}} class="h-dvh bg-background text-foreground" as |inspector|>
      <inspector.Content>
        <WindowFrame @fill={{true}} as |frame|>
          {{! On the iPhone Duo outer screen, the window has a rail. The trigger goes there.
               The inspector is round the window, so the window's Toolbar holds it. }}
          <frame.Toolbar><inspector.Trigger /></frame.Toolbar>
          <frame.TitleBar>
            <TitleBar @variant="expanded" @controls={{controls}} as |bar|>
              <bar.Title>{{TITLE}}</bar.Title>
              {{#unless frame.hasToolbar}}
                <bar.Trailing>
                  <inspector.Trigger class="max-md:size-11" />
                </bar.Trailing>
              {{/unless}}
              <bar.Toolbar class="overflow-x-auto">
                <DocumentToolbar />
              </bar.Toolbar>
            </TitleBar>
          </frame.TitleBar>
          {{! The body scrolls and holds no control, so it has a tab stop for the keyboard. }}
          <frame.Body
            tabindex="0"
            class="bg-muted outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"
          >
            <Canvas @zoom={{this.zoom}} />
          </frame.Body>
          <frame.StatusBar>
            <StatusBar class="max-md:[--status-bar-height:2.75rem]" as |status|>
              <status.Leading>
                <status.Item>{{WORDS}} words</status.Item>
              </status.Leading>
              <status.Trailing class="gap-1">
                <Button
                  @variant="ghost"
                  @size="icon-xs"
                  aria-label="Zoom out"
                  class="size-5 max-md:size-11"
                  {{on "click" (fn this.zoomBy -10)}}
                >
                  <Icon @icon={{Minus}} />
                </Button>
                <status.Item class="min-w-9 justify-center">{{this.zoom}}%</status.Item>
                <Button
                  @variant="ghost"
                  @size="icon-xs"
                  aria-label="Zoom in"
                  class="size-5 max-md:size-11"
                  {{on "click" (fn this.zoomBy 10)}}
                >
                  <Icon @icon={{Plus}} />
                </Button>
              </status.Trailing>
            </StatusBar>
          </frame.StatusBar>
        </WindowFrame>
      </inspector.Content>
      <inspector.Pane @label="Inspector" @material={{true}} as |pane|>
        {{! In the sheet of a phone, the tabs keep clear of the close button. }}
        <pane.Body class={{if inspector.isCompact "pt-12"}}>
          <Tabs @defaultValue="format" as |tabs|>
            <tabs.List class="w-full max-md:h-11">
              <tabs.Trigger @value="format">Format</tabs.Trigger>
              <tabs.Trigger @value="arrange">Arrange</tabs.Trigger>
            </tabs.List>
            <tabs.Content @value="format"><FormatPanel /></tabs.Content>
            <tabs.Content @value="arrange"><ArrangePanel /></tabs.Content>
          </Tabs>
        </pane.Body>
      </inspector.Pane>
    </Inspector>
  </template>
}
