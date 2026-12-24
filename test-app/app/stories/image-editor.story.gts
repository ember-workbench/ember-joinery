import { ImageEditor } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const onSave = (image: Blob) => console.log('ImageEditor save', image)
const types = ['image/png', 'image/jpeg', 'image/webp']
const typeOf = (value: unknown): string =>
  types.includes(String(value)) ? String(value) : 'image/png'

// A picture drawn as SVG, so the story needs no file: a sky, a sun and a hill.
const PICTURE = URL.createObjectURL(
  new Blob(
    [
      `<svg xmlns="http://www.w3.org/2000/svg" width="640" height="420" viewBox="0 0 640 420">
        <rect width="640" height="420" fill="#38bdf8"/>
        <circle cx="140" cy="110" r="56" fill="#facc15"/>
        <path d="M0 300 Q 200 200 400 290 T 640 260 V 420 H 0 Z" fill="#16a34a"/>
      </svg>`,
    ],
    { type: 'image/svg+xml' },
  ),
)

export const story = {
  name: 'Joinery/Image Editor',
  props: createStoryProps({
    type: {
      type: 'select',
      label: 'Save as',
      defaultValue: 'image/png',
      options: types,
    },
    color: { type: 'string', label: 'Mark colour', defaultValue: '#e11d48' },
  }),
}

export const template = <template>
  <div style="width: 760px;">
    <ImageEditor
      @src={{PICTURE}}
      @alt="A sun over a green hill"
      @type={{typeOf story.props.type}}
      @color={{story.props.color}}
      @onSave={{onSave}}
    />
  </div>
</template>
