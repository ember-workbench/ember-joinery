import { StatusBar } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  message: { type: 'string', label: 'Live message', defaultValue: 'Saved' },
  live: { type: 'boolean', label: 'Live', defaultValue: true },
})

export const story = { name: 'Joinery/StatusBar', props }

export const template = <template>
  <StatusBar as |bar|>
    <bar.Leading>
      <bar.Item>main</bar.Item>
      <bar.Item @live={{story.props.live}}>{{story.props.message}}</bar.Item>
    </bar.Leading>
    <bar.Center><bar.Item>12 items</bar.Item></bar.Center>
    <bar.Trailing><bar.Item>UTF-8</bar.Item></bar.Trailing>
  </StatusBar>
</template>
