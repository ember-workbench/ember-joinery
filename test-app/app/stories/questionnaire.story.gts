import { Questionnaire } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const shortcutsOf = (mode: string) => (mode === 'letters' || mode === 'numbers' ? mode : undefined)

export const story = {
  name: 'Joinery/Questionnaire',
  props: createStoryProps({
    title: {
      type: 'string',
      label: 'First question',
      defaultValue: 'What should the agent build next?',
    },
    shortcuts: {
      type: 'select',
      label: 'Shortcuts',
      defaultValue: 'letters',
      options: ['none', 'letters', 'numbers'],
    },
    multiple: { type: 'boolean', label: 'Second question: multiple', defaultValue: false },
  }),
  actions: createStoryActions({
    onItemChange: (item: string) => `item: ${item}`,
    onSubmit: (event: SubmitEvent) => {
      event.preventDefault()
      const data = new FormData(event.currentTarget as HTMLFormElement)
      return `submitted ${JSON.stringify(Object.fromEntries(data))}`
    },
  }),
}

export const template = <template>
  <div style="max-width: 28rem;">
    <Questionnaire
      @shortcuts={{shortcutsOf story.props.shortcuts}}
      @onItemChange={{story.actions.onItemChange}}
      @onSubmit={{story.actions.onSubmit}}
      as |q|
    >
      <q.Progress />
      <q.Item @name="direction" @required={{true}} as |i|>
        <i.Title>{{story.props.title}}</i.Title>
        <i.Description>Choose a direction or describe another task.</i.Description>
        <i.Choices>
          <i.Choice @value="tool-calls">Tool call timeline</i.Choice>
          <i.Choice @value="approvals">Approval checkpoints</i.Choice>
          <i.Input aria-label="Another agent feature" placeholder="Describe another feature…" />
        </i.Choices>
        <i.Error />
      </q.Item>
      <q.Item @name="timing" @multiple={{story.props.multiple}} as |i|>
        <i.Title>When should work begin?</i.Title>
        <i.Choices>
          <i.Choice @value="now">Start now</i.Choice>
          <i.Choice @value="next-cycle">Next development cycle</i.Choice>
          <i.Choice @value="backlog">Add it to the backlog</i.Choice>
        </i.Choices>
        <i.Error />
      </q.Item>
      <q.Actions>
        <q.Previous />
        <q.Skip />
        <q.Next>Next</q.Next>
        <q.Submit>Save plan</q.Submit>
      </q.Actions>
    </Questionnaire>
  </div>
</template>
