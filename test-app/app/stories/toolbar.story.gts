import { Bold, Italic, Underline } from 'lucide'
import { Button, Icon, Toolbar } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  orientation: {
    type: 'select',
    label: 'Orientation',
    defaultValue: 'horizontal',
    options: ['horizontal', 'vertical'],
  },
  size: {
    type: 'select',
    label: 'Size',
    defaultValue: 'default',
    options: ['sm', 'default', 'lg'],
  },
  loop: { type: 'boolean', label: 'Loop', defaultValue: true },
})

export const story = {
  name: 'Joinery/Toolbar',
  props,
}

export const template = <template>
  <Toolbar
    @orientation={{story.props.orientation}}
    @size={{story.props.size}}
    @loop={{story.props.loop}}
    aria-label="Text formatting"
    style="padding: 0.25rem; border: 1px solid var(--border); border-radius: 0.5rem"
    as |t|
  >
    <t.Group aria-label="Style">
      <Button @variant="ghost" @size="icon" aria-label="Bold" {{t.item}}>
        <Icon @icon={{Bold}} />
      </Button>
      <Button @variant="ghost" @size="icon" aria-label="Italic" {{t.item}}>
        <Icon @icon={{Italic}} />
      </Button>
      <Button @variant="ghost" @size="icon" aria-label="Underline" {{t.item}}>
        <Icon @icon={{Underline}} />
      </Button>
    </t.Group>
    <t.Separator />
    <Button @variant="outline" @size="sm" {{t.item}}>Share</Button>
  </Toolbar>
</template>
