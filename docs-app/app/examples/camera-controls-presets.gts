import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { CameraControls, type Camera3D, type CameraPreset } from '@ember-joinery/ember'

const PRESETS: CameraPreset[] = [
  { name: 'front', label: 'Front', state: { azimuth: 0, elevation: 0 } },
  { name: 'back', label: 'Back', state: { azimuth: 180, elevation: 0 } },
  { name: 'overview', label: 'Overview', state: { azimuth: 45, elevation: 35, distance: 12 } },
]

export default class CameraControlsPresets extends Component {
  @tracked state: Camera3D = { target: [0, 0, 0], azimuth: 0, elevation: 10, distance: 8 }

  update = (state: Camera3D): void => {
    this.state = state
  }

  <template>
    <div class="flex w-full max-w-xl flex-col gap-2">
      <CameraControls
        @label="Building"
        @name="building"
        @state={{this.state}}
        @onChange={{this.update}}
        @presets={{PRESETS}}
        @minDistance={{4}}
        @maxDistance={{20}}
        @minElevation={{0}}
        @maxElevation={{80}}
        as |cc|
      >
        <cc.View class="flex h-48 items-center justify-center">
          <p class="text-sm text-foreground" aria-hidden="true">{{cc.description}}</p>
        </cc.View>
        <cc.Toolbar />
      </CameraControls>
      <p class="text-sm text-muted-foreground" data-test-state>
        azimuth
        {{this.state.azimuth}}, elevation
        {{this.state.elevation}}, distance
        {{this.state.distance}}
      </p>
    </div>
  </template>
}
