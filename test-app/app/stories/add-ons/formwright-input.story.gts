import { Form } from '@ember-formwright/ember'
import { FieldGroup } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

// A loose model: the story picks the control at runtime, so no one control's value types the path.
const model: Record<string, unknown> = { value: 'ada_lovelace' }

export const story = {
  name: 'Joinery Add-ons/Formwright/Input',
  props: createStoryProps({
    label: { type: 'string', label: 'Label', defaultValue: 'Username' },
    hint: { type: 'string', label: 'Hint', defaultValue: 'Your public display name.' },
    required: { type: 'boolean', label: 'Required', defaultValue: false },
    disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
    type: {
      type: 'select',
      label: 'Type',
      defaultValue: 'text',
      options: [
        'text',
        'email',
        'password',
        'number',
        'search',
        'tel',
        'url',
        'date',
        'time',
        'color',
      ],
    },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'shadcn' },
  }),
  actions: createStoryActions({
    onChange: (path: string, value: unknown) => `${path}: ${JSON.stringify(value)}`,
  }),
}

export const template = <template>
  <Form
    @model={{model}}
    @name="story"
    @onChange={{story.actions.onChange}}
    style="max-width: 24rem;"
    as |f|
  >
    <FieldGroup>
      <f.Field
        @for="value"
        @control={{story.props.type}}
        @placeholder={{story.props.placeholder}}
        @label={{story.props.label}}
        @hint={{story.props.hint}}
        @required={{story.props.required}}
        @disabled={{story.props.disabled}}
      />
    </FieldGroup>
  </Form>
</template>
