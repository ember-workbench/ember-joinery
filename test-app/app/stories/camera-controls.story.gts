import { CameraControls } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

export const story = {
  name: 'Joinery/Camera Controls',
  props: createStoryProps({
    orbitStep: { type: 'number', label: 'Orbit step (°)', defaultValue: 15, min: 1, max: 90 },
    minDistance: { type: 'number', label: 'Min distance', defaultValue: 0.5, min: 0.1, max: 10 },
    maxDistance: { type: 'number', label: 'Max distance', defaultValue: 100, min: 10, max: 500 },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  }),
}

export const template = <template>
  <div style="width: 560px;">
    <CameraControls
      @label="Camera"
      @orbitStep={{story.props.orbitStep}}
      @minDistance={{story.props.minDistance}}
      @maxDistance={{story.props.maxDistance}}
      @disabled={{story.props.disabled}}
      as |cc|
    >
      <cc.View>
        <p style="padding: 1rem;">{{cc.description}}</p>
      </cc.View>
      <cc.Toolbar />
    </CameraControls>
  </div>
</template>
