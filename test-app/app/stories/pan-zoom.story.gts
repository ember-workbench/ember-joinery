import { PanZoom } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Pan Zoom',
  props: createStoryProps({
    minZoom: { type: 'number', label: 'Min zoom', defaultValue: 0.25, min: 0.1, max: 1 },
    maxZoom: { type: 'number', label: 'Max zoom', defaultValue: 8, min: 1, max: 16 },
    step: { type: 'number', label: 'Step (px)', defaultValue: 40, min: 10, max: 200 },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
}

export const template = <template>
  <div style="width: 480px;">
    <PanZoom
      @label="Gradient"
      @minZoom={{story.props.minZoom}}
      @maxZoom={{story.props.maxZoom}}
      @step={{story.props.step}}
      @disabled={{story.props.disabled}}
      as |pz|
    >
      <pz.Content>
        <div
          role="img"
          aria-label="A gradient"
          style="width: 640px; height: 400px; background: linear-gradient(135deg, #6366f1, #ec4899); display: flex; align-items: center; justify-content: center; color: white; font-weight: 600;"
        >640 × 400</div>
      </pz.Content>
      <pz.Toolbar />
    </PanZoom>
  </div>
</template>
