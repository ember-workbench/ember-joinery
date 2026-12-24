import { tracked } from '@glimmer/tracking'
import { Form } from '@ember-formwright/ember'
import { Icon, asButton } from '@ember-joinery/ember'
import { setupJoineryForms } from '@ember-joinery/formwright'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { ArrowDown, ArrowUp, Trash2 } from 'lucide'

// Registers Joinery's controls and layouts with Formwright, as an app does once at boot.
setupJoineryForms()

class LineItem {
  @tracked description = ''
  @tracked quantity: number | null = 1

  constructor(description = '', quantity = 1) {
    this.description = description
    this.quantity = quantity
  }
}

class Invoice {
  @tracked items = [new LineItem('Design'), new LineItem('Build', 3)]
}

const model = new Invoice()
const newItem = () => new LineItem()

export const story = {
  name: 'Joinery Add-ons/Formwright/List',
  props: createStoryProps({
    legend: { type: 'string', label: 'Legend', defaultValue: 'Line items' },
    joineryButtons: { type: 'boolean', label: 'Joinery buttons (asButton)', defaultValue: true },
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
    style="max-width: 32rem;"
    as |f|
  >
    <f.List @for="items" @add={{newItem}} @legend={{story.props.legend}} as |l|>
      <l.Item as |i|>
        <i.Field @for="description" @label="Description" />
        <i.Field @for="quantity" @control="number" @label="Quantity" />
        {{#if story.props.joineryButtons}}
          <i.MoveUp {{asButton variant="ghost" size="icon"}}><Icon @icon={{ArrowUp}} /></i.MoveUp>
          <i.MoveDown {{asButton variant="ghost" size="icon"}}><Icon
              @icon={{ArrowDown}}
            /></i.MoveDown>
          <i.Remove {{asButton variant="ghost" size="icon"}}><Icon @icon={{Trash2}} /></i.Remove>
        {{else}}
          <i.MoveUp />
          <i.MoveDown />
          <i.Remove />
        {{/if}}
      </l.Item>
      {{#if story.props.joineryButtons}}
        <l.Add {{asButton variant="outline" size="sm"}}>Add line item</l.Add>
      {{else}}
        <l.Add />
      {{/if}}
    </f.List>
  </Form>
</template>
