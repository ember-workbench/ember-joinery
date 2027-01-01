import { AspectRatio } from '@ember-joinery/ember'
import { htmlSafe } from '@ember/template'
import { createStoryProps } from '@jig-ts/ember'

const ratios: Record<string, number> = {
  '16 / 9': 16 / 9,
  '4 / 3': 4 / 3,
  '1 / 1': 1,
  '9 / 16': 9 / 16,
}
const toRatio = (key: string): number => ratios[key] ?? 1
const widthOf = (width: number) => htmlSafe(`width: ${width}px;`)

export const story = {
  name: 'Joinery/Aspect Ratio',
  props: createStoryProps({
    ratio: {
      type: 'select',
      label: 'Ratio',
      defaultValue: '16 / 9',
      options: ['16 / 9', '4 / 3', '1 / 1', '9 / 16'],
    },
    width: { type: 'number', label: 'Width (px)', defaultValue: 320, min: 80, max: 800 },
  }),
}

export const template = <template>
  <div style={{widthOf story.props.width}}>
    <AspectRatio @ratio={{toRatio story.props.ratio}}>
      <div
        role="img"
        aria-label="A gradient that fills the box"
        style="position: absolute; inset: 0; border-radius: 0.5rem; background: linear-gradient(135deg, #6366f1, #ec4899); display: flex; align-items: center; justify-content: center; color: white; font-weight: 600;"
      >{{story.props.ratio}}</div>
    </AspectRatio>
  </div>
</template>
