import { AppLauncher, Badge, Icon } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'
import { Calendar, Folder, Mail } from 'lucide'

const props = createStoryProps({
  title: { type: 'string', label: 'Title of the group', defaultValue: 'Work' },
  description: {
    type: 'string',
    label: 'Description',
    defaultValue: 'Read and write messages.',
  },
  isAvailable: { type: 'boolean', label: 'Calendar is available', defaultValue: false },
})

export const story = { name: 'Joinery/AppLauncher', props }

export const template = <template>
  <AppLauncher as |launcher|>
    <launcher.Group @title={{story.props.title}} as |group|>
      <group.App as |app|>
        <app.Icon
          style="--app-launcher-icon-background: #1d4ed8; --app-launcher-icon-color: #fff"
        ><Icon @icon={{Mail}} /></app.Icon>
        <app.Link href="#mail">Mail</app.Link>
        <app.Description>{{story.props.description}}</app.Description>
      </group.App>
      <group.App as |app|>
        <app.Icon
          style="--app-launcher-icon-background: #b91c1c; --app-launcher-icon-color: #fff"
        ><Icon @icon={{Calendar}} /></app.Icon>
        {{#if story.props.isAvailable}}
          <app.Link href="#calendar">Calendar</app.Link>
        {{else}}
          <app.Title>Calendar</app.Title>
        {{/if}}
        <app.Description>Plan the week.</app.Description>
        {{#unless story.props.isAvailable}}<Badge @variant="secondary">Coming soon</Badge>{{/unless}}
      </group.App>
      <group.App as |app|>
        <app.Icon><Icon @icon={{Folder}} /></app.Icon>
        <app.Link href="#files">Files</app.Link>
      </group.App>
    </launcher.Group>
  </AppLauncher>
</template>
