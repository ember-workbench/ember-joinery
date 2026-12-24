import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { PanZoom, type Camera2D } from '@ember-joinery/ember'

const round = (n: number): number => Math.round(n)
const CELLS = Array.from({ length: 16 }, (_, index) => index + 1)

export default class PanZoomControlled extends Component {
  @tracked state: Camera2D = { x: -80, y: -40, zoom: 1.5 }

  update = (state: Camera2D): void => {
    this.state = state
  }

  <template>
    <div class="flex w-full max-w-xl flex-col gap-2">
      <PanZoom
        @label="Grid"
        @name="grid"
        @state={{this.state}}
        @onChange={{this.update}}
        @minZoom={{0.5}}
        @maxZoom={{4}}
        @step={{80}}
        class="h-64"
        as |pz|
      >
        <pz.Content>
          <div class="grid w-[480px] grid-cols-4 gap-2 p-2">
            {{#each CELLS as |cell|}}
              <div
                class="flex aspect-square items-center justify-center rounded-md bg-background text-sm"
              >
                {{cell}}
              </div>
            {{/each}}
          </div>
        </pz.Content>
        <pz.Toolbar />
      </PanZoom>
      <p class="text-sm text-muted-foreground" data-test-state>
        x
        {{round this.state.x}}, y
        {{round this.state.y}}, zoom
        {{this.state.zoom}}
      </p>
    </div>
  </template>
}
