import { Kbd, KbdGroup } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const keys = (combo: string) => combo.split('+').map(key => key.trim())

export const story = {
  name: 'Joinery/Kbd',
  parameters: {
    layout: 'centered',
  },
  props: createStoryProps({
    combo: {
      type: 'string',
      label: 'Keys',
      defaultValue: '⌘ + Shift + K',
      description: 'Keys, split by "+".',
    },
  }),
}

export const template = <template>
  <KbdGroup>
    {{#each (keys story.props.combo) as |key|}}
      <Kbd>{{key}}</Kbd>
    {{/each}}
  </KbdGroup>
</template>
