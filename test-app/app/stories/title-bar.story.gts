import { Button, TitleBar } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  variant: {
    type: 'select',
    label: 'Variant',
    defaultValue: 'unified',
    options: ['unified', 'unified-compact', 'expanded'],
  },
  controls: {
    type: 'select',
    label: 'Controls',
    defaultValue: 'none',
    options: ['none', 'start', 'overlay'],
  },
  scrollEdge: {
    type: 'select',
    label: 'Scroll edge',
    defaultValue: 'hard',
    options: ['hard', 'soft', 'none'],
  },
  draggable: { type: 'boolean', label: 'Draggable', defaultValue: true },
  inactive: { type: 'boolean', label: 'Inactive', defaultValue: false },
  subtitle: { type: 'string', label: 'Subtitle', defaultValue: '3 messages' },
})

export const story = { name: 'Joinery/TitleBar', props }

export const template = <template>
  <TitleBar
    @variant={{story.props.variant}}
    @controls={{story.props.controls}}
    @scrollEdge={{story.props.scrollEdge}}
    @draggable={{story.props.draggable}}
    @inactive={{story.props.inactive}}
    as |bar|
  >
    <bar.TrafficLights />
    <bar.Title @subtitle={{story.props.subtitle}}>Inbox</bar.Title>
    <bar.Toolbar><Button @variant="ghost" @size="sm">New</Button></bar.Toolbar>
    <bar.Trailing><Button @variant="ghost" @size="sm">Share</Button></bar.Trailing>
  </TitleBar>
</template>
