import { Button, NavigationBar, NavigationBarLargeTitle } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  title: { type: 'string', label: 'Title', defaultValue: 'Contacts' },
  largeTitle: { type: 'boolean', label: 'Large title', defaultValue: true },
  scrollEdge: {
    type: 'select',
    label: 'Scroll edge',
    defaultValue: 'soft',
    options: ['soft', 'hard', 'none'],
  },
})

export const story = {
  name: 'Joinery/NavigationBar',
  props,
}

export const template = <template>
  <article
    style="width: 100%; max-width: 24rem; height: 20rem; overflow: auto; border: 1px solid var(--border); border-radius: 0.75rem"
  >
    <NavigationBar
      @largeTitle={{story.props.largeTitle}}
      @scrollEdge={{story.props.scrollEdge}}
      as |bar|
    >
      <bar.Leading><Button @variant="ghost" @size="sm">Back</Button></bar.Leading>
      <bar.Title>{{story.props.title}}</bar.Title>
      <bar.Trailing><Button @variant="ghost" @size="sm">Edit</Button></bar.Trailing>
    </NavigationBar>
    {{#if story.props.largeTitle}}
      <NavigationBarLargeTitle>{{story.props.title}}</NavigationBarLargeTitle>
    {{/if}}
    <p style="height: 40rem; padding: 1rem; font-size: 0.875rem">Scroll the content under the bar.</p>
  </article>
</template>
