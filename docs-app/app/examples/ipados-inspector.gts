import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Inspector, NavigationBar } from '@ember-joinery/ember'
import FrameFields from './ipados-inspector/frame-fields.gts'
import FrameGrid from './ipados-inspector/frame-grid.gts'
import { DOCUMENT, FRAMES, type Frame, type FrameField } from './ipados-inspector/data.ts'

/**
 * A document with an inspector that fills the window. The document scrolls below its
 * navigation bar. The inspector is a pane at the end in a wide window, and a sheet in a narrow
 * window.
 */
export default class IpadosInspector extends Component {
  @tracked frames = FRAMES

  /** The number of the frame that the inspector shows. */
  @tracked selected = 1

  get frame(): Frame {
    return this.frames.find(candidate => candidate.number === this.selected)!
  }

  select = (item: Frame) => {
    this.selected = item.number
  }

  /** Changes a field of the selected frame. A toggle group gives an empty value: no change. */
  change = (field: FrameField, value: string) => {
    if (field === 'shot' && !value) return
    const frame = this.frame
    this.frames = this.frames.map(candidate =>
      candidate === frame ? { ...candidate, [field]: value } : candidate,
    )
  }

  <template>
    {{! An app removes "@cookieName": it stops the guide's previews from sharing their state. }}
    <Inspector
      @name="storyboard"
      @cookieName={{false}}
      @toolbar="auto"
      class="h-dvh bg-background text-foreground"
      as |inspector|
    >
      {{! On a screen with a rail, the trigger goes to the rail. The bar then has no trigger. }}
      <inspector.Toolbar><inspector.Trigger class="size-11" /></inspector.Toolbar>
      <inspector.Content>
        <main aria-label="Storyboard" class="min-h-full">
          <NavigationBar as |bar|>
            <bar.Title>{{DOCUMENT}}</bar.Title>
            {{#unless inspector.hasToolbar}}
              <bar.Trailing>
                <inspector.Trigger class="size-11" />
              </bar.Trailing>
            {{/unless}}
          </NavigationBar>
          <FrameGrid @frames={{this.frames}} @selected={{this.frame}} @onSelect={{this.select}} />
        </main>
      </inspector.Content>
      <inspector.Pane @label="Frame" @material={{true}} class="pe-(--jn-safe-right)" as |pane|>
        <pane.Header
          class="[[data-jn-inspector-pane=inline]>&]:pt-[calc(var(--jn-safe-top)+0.5rem)]"
        >
          <pane.Title>Frame {{this.frame.number}}</pane.Title>
        </pane.Header>
        <pane.Body class="pb-[calc(var(--jn-safe-bottom)+1rem)]">
          <FrameFields @frame={{this.frame}} @onChange={{this.change}} />
        </pane.Body>
      </inspector.Pane>
    </Inspector>
  </template>
}
