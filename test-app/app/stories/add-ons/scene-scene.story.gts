import { CameraControls } from '@ember-joinery/ember'
import { Scene } from '@ember-joinery/scene'
import { createStoryProps } from '@jig-ts/ember'
import { BoxGeometry, Mesh, MeshNormalMaterial, Scene as ThreeScene } from 'three'

const box = new ThreeScene()
box.add(new Mesh(new BoxGeometry(1.5, 1.5, 1.5), new MeshNormalMaterial()))

export const story = {
  name: 'Joinery Add-ons/Scene/Scene',
  props: createStoryProps({
    fov: { type: 'number', label: 'Field of view (°)', defaultValue: 50, min: 20, max: 100 },
    fallback: { type: 'string', label: 'Fallback text', defaultValue: '' },
  }),
}

export const template = <template>
  <div style="width: 560px;">
    <CameraControls @label="A box" as |cc|>
      <cc.View style="height: 320px;">
        <Scene
          @scene={{box}}
          @state={{cc.state}}
          @fov={{story.props.fov}}
          @fallback={{if story.props.fallback story.props.fallback}}
        />
      </cc.View>
      <cc.Toolbar />
    </CameraControls>
  </div>
</template>
