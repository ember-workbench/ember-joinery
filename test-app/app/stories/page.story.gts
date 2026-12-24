import { Button, Page } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  variant: {
    type: 'select',
    label: 'Variant',
    defaultValue: 'panel',
    options: ['panel', 'settings'],
  },
  sticky: { type: 'boolean', label: 'Sticky header', defaultValue: false },
  title: { type: 'string', label: 'Title', defaultValue: 'Contacts' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: 'Everyone you have talked to.',
  },
  nav: { type: 'boolean', label: 'Nav', defaultValue: true },
  actions: { type: 'boolean', label: 'Actions', defaultValue: true },
})

export const story = {
  name: 'Joinery/Page',
  props,
}

const contacts = ['Ada Lovelace', 'Grace Hopper', 'Katherine Johnson']

export const template = <template>
  <Page
    @variant={{story.props.variant}}
    style="width: 100%; border: 1px solid var(--border); border-radius: 0.5rem"
    as |page|
  >
    <page.Header @sticky={{story.props.sticky}}>
      {{#if story.props.nav}}
        <page.Nav><Button @variant="ghost" @size="sm">Back</Button></page.Nav>
      {{/if}}
      <page.Title>{{story.props.title}}</page.Title>
      <page.Description>{{story.props.description}}</page.Description>
      {{#if story.props.actions}}
        <page.Actions><Button @size="sm">Add contact</Button></page.Actions>
      {{/if}}
    </page.Header>
    <page.Body>
      <ul style="display: grid; gap: 0.5rem; margin: 0; padding: 0; list-style: none">
        {{#each contacts as |contact|}}
          <li
            style="padding: 0.5rem 0.75rem; border: 1px solid var(--border); border-radius: 0.375rem; font-size: 0.875rem"
          >{{contact}}</li>
        {{/each}}
      </ul>
    </page.Body>
  </Page>
</template>
