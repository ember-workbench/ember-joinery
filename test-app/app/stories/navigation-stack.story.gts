import { on } from '@ember/modifier'
import { Button, NavigationBar, NavigationStack } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  depth: { type: 'number', label: 'Depth', defaultValue: 1, min: 0, max: 5, step: 1 },
  label: { type: 'string', label: 'Back label', defaultValue: 'Back' },
  always: { type: 'boolean', label: 'Always show the back button', defaultValue: false },
  edgeSwipe: { type: 'boolean', label: 'Edge swipe', defaultValue: true },
})

export const story = {
  name: 'Joinery/NavigationStack',
  props,
  actions: createStoryActions({
    onBack: () => {
      props.depth = Math.max(0, props.depth - 1)
      return `depth: ${props.depth}`
    },
  }),
}

const push = () => (props.depth = props.depth + 1)

export const template = <template>
  <article
    style="width: 100%; max-width: 24rem; height: 20rem; overflow: hidden; border: 1px solid var(--border); border-radius: 0.75rem"
  >
    <NavigationStack
      @depth={{story.props.depth}}
      @onBack={{story.actions.onBack}}
      @edgeSwipe={{story.props.edgeSwipe}}
      as |stack|
    >
      <NavigationBar as |bar|>
        <bar.Leading>
          <stack.BackButton @label={{story.props.label}} @always={{story.props.always}} />
        </bar.Leading>
        <bar.Title>Screen {{stack.depth}}</bar.Title>
      </NavigationBar>
      <div style="padding: 1rem">
        <Button @variant="outline" {{on "click" push}}>Push a screen</Button>
      </div>
    </NavigationStack>
  </article>
</template>
