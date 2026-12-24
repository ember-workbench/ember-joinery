import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Form } from '@ember-formwright/ember'
import { Card, Field, FieldDescription, FieldError, Icon, asButton } from '@ember-joinery/ember'
import { ArrowDown, ArrowUp, Plus, Trash2 } from 'lucide'
import * as z from 'zod'
import { showSubmitted } from './formwright/submitted.gts'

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

const formSchema = z.object({
  items: z
    .array(
      z.object({
        description: z.string().min(1, 'Enter a description.'),
        quantity: z.number('Enter a quantity.').int().min(1, 'Enter 1 or more.'),
      }),
    )
    .min(1, 'Add at least one line item.'),
})

const newItem = () => new LineItem()

/** Whether the list has one item: its Remove button is then disabled. */
const isOnly = (items: readonly unknown[]) => items.length === 1

/*
 * Formwright's `f.List` in a Joinery form. Each line item is a row of Fields. Its move and
 * remove buttons are Joinery's ghost icon Buttons (`{{asButton}}`), and the add button is an
 * outline Button.
 */
export default class FormwrightList extends Component {
  model = new Invoice()

  submit = (model: Invoice) =>
    showSubmitted({
      items: model.items.map(({ description, quantity }) => ({ description, quantity })),
    })

  <template>
    <Card class="w-full sm:max-w-lg" as |c|>
      <c.Header class="border-b">
        <c.Title>Invoice</c.Title>
        <c.Description>Add the work to bill.</c.Description>
      </c.Header>
      <Form
        @model={{this.model}}
        @name="invoice"
        @validator={{formSchema}}
        @onSubmit={{this.submit}}
        class="contents"
        as |f|
      >
        <c.Content>
          <f.List @for="items" @add={{newItem}} @legend="Line items" as |l|>
            <FieldDescription>Each line item is a row. Move a row up or down to sort it.</FieldDescription>
            <l.Item as |item|>
              <item.Field @for="description" @label="Description" />
              <item.Field @for="quantity" @control="number" @label="Quantity" @min={{1}} />
              <item.MoveUp {{asButton variant="ghost" size="icon"}}>
                <Icon @icon={{ArrowUp}} />
              </item.MoveUp>
              <item.MoveDown {{asButton variant="ghost" size="icon"}}>
                <Icon @icon={{ArrowDown}} />
              </item.MoveDown>
              <item.Remove @disabled={{isOnly l.items}} {{asButton variant="ghost" size="icon"}}>
                <Icon @icon={{Trash2}} />
              </item.Remove>
            </l.Item>
            {{#each f.state.errors.items as |message|}}
              <FieldError>{{message}}</FieldError>
            {{/each}}
            <l.Add {{asButton variant="outline" size="sm"}}>
              <Icon @icon={{Plus}} />
              Add line item
            </l.Add>
          </f.List>
        </c.Content>
        <c.Footer class="border-t">
          <Field @orientation="horizontal">
            <f.Reset {{asButton variant="outline"}}>Reset</f.Reset>
            <f.Submit {{asButton}}>Save</f.Submit>
          </Field>
        </c.Footer>
      </Form>
    </Card>
  </template>
}
