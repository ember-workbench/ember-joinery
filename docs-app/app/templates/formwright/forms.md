# Forms

Build forms in Ember with Formwright and Zod, in Joinery's Field anatomy. This page ports
upstream's [React Hook Form](https://ui.shadcn.com/docs/forms/react-hook-form) guide, and its
forms, to Formwright.

Upstream builds most of its forms three times, once for each library (React Hook Form, TanStack
Form and Formisch). Each form is the same each time. Thus, this page builds each form
once, on Formwright, and each example names the upstream forms that it rebuilds. Upstream's two
Next.js forms submit to a server action. They are forms of their own (`form-next-demo` and
`form-next-complex`), and each has its own example here, under [Submitting](#submitting).

## Demo

We build the following form. It has a text input and a textarea. On submit, Formwright validates
the form data and shows any errors.

<div class="callout">

**Note:** Formwright's `<form>` has `novalidate`. Thus, the browser's own validation does not run
on submit, and the schema's errors show. Upstream's demo does this on purpose. To also get the
browser's validation, add `required` and similar attributes to a control.

</div>

<Example @name="formwright-demo" @title="Bug Report" />

## Approach

The form uses Formwright for its state, validation and saving, and Joinery for its look:

- Formwright's `<Form>` holds the model and validates it. Each `<f.Field>` edits one path of the
  model.
- `setupJoineryForms()` makes each field's control a Joinery component. It sets out the field in
  shadcn's Field anatomy. You do not write a `<Controller>` or a `<Field>` by hand.
- Client-side validation with any [Standard Schema](https://standardschema.dev): Zod here.

## Anatomy

Here is a field, and what it renders:

```gts
<f.Field
  @for="title"
  @label="Bug Title"
  @placeholder="Login button not working on mobile"
  @hint="Provide a concise title for your bug report."
/>
```

```html
<div role="group" data-slot="field" data-orientation="vertical" data-invalid="true">
  <label data-slot="field-label" for="fw-1">Bug Title</label>
  <input data-slot="input" id="fw-1" aria-invalid="true" aria-describedby="fw-1-hint fw-1-errors" />
  <p data-slot="field-description" id="fw-1-hint">Provide a concise title for your bug report.</p>
  <div data-slot="field-error" role="alert" id="fw-1-errors">…</div>
</div>
```

The error is there only while the field is invalid, as upstream's `fieldState.invalid &&
<FieldError>` is. Formwright's own wrappers around the field and its control stay in the DOM,
with Formwright's `data-test-fw-*` attributes. But they take no box (`display: contents`).

## Form

### Create a form schema

First, define the shape of the form with a Zod schema.

<div class="callout">

**Note:** Upstream's examples use zod 3. These examples use zod 4, which Formwright reads as a
Standard Schema. Any other Standard Schema library also works, or a function that returns the
errors.

</div>

```ts
import * as z from 'zod'

const formSchema = z.object({
  title: z
    .string()
    .min(5, 'Bug title must be at least 5 characters.')
    .max(32, 'Bug title must be at most 32 characters.'),
  description: z
    .string()
    .min(20, 'Description must be at least 20 characters.')
    .max(100, 'Description must be at most 100 characters.'),
})
```

### Set up the form

Next, give Formwright's `<Form>` the model it edits, the schema, and what to do on submit:

```gts
import Component from '@glimmer/component'
import { Form } from '@ember-formwright/ember'

export default class BugReportForm extends Component {
  model = { title: '', description: '' }

  onSubmit = (data: { title: string; description: string }) => {
    // Do something with the form values.
    console.log(data)
  }

  <template>
    <Form @model={{this.model}} @validator={{formSchema}} @onSubmit={{this.onSubmit}} as |f|>
      {{! Build the form here }}
    </Form>
  </template>
}
```

### Build the form

Now build the form with `<f.Field>`, which renders the label, the control, the hint and the
errors. A field's block passes arguments to its control (`<field.Control @rows={{6}} />`). Or
the block puts the control in an [Input Group](/components/input-group.md) with a count next to
it.

```gts
<FieldGroup>
  <f.Field @for="title" @label="Bug Title" @placeholder="Login button not working on mobile" />
  <f.Field @for="description" @control="textarea" @label="Description" as |field|>
    <InputGroup as |g|>
      <field.Control @group={{g}} @rows={{6}} class="min-h-24 resize-none" />
      <g.Addon @align="block-end">
        <g.Text class="tabular-nums">{{field.value.length}}/100 characters</g.Text>
      </g.Addon>
    </InputGroup>
  </f.Field>
</FieldGroup>
<f.Reset {{asButton variant="outline"}}>Reset</f.Reset>
<f.Submit {{asButton}}>Submit</f.Submit>
```

### Done

That is all. You now have an accessible form with client-side validation.

When you submit a valid form, Formwright calls `@onSubmit` with the model. If the form is not
valid, each field shows its errors, and focus moves to the first invalid control.

## Validation

### Client-side Validation

Formwright validates the model with the schema that you give `@validator`. That is a Standard
Schema (Zod, Valibot, ArkType…), or a function from the model to its errors.

```ts
const validate = (model: { title: string }) => (model.title ? {} : { title: ['Enter a title.'] })
```

### When it validates

Formwright validates on submit, as React Hook Form's default `onSubmit` mode does. After a
failed submit, it validates again on every change, so each error clears when the user fixes it.
Formwright has no other modes. `@onChange` hears each change, so you can validate a field of
your own sooner.

## Displaying Errors

Each field shows its own errors. The layout marks the field `data-invalid` and the control
`aria-invalid`. It renders a `FieldError` (`role="alert"`) under the control, and the control's
`aria-describedby` names it. One error is a line of text. Several errors are a list (Zod reports
every rule that a value breaks). Errors for a path that no field shows, such as a list's own
errors, are in `f.state.errors`.

## Working with Different Field Types

### Input

- An input is a field's default control, `@control="input"`. Each of `email`, `password`, `url`
  and the rest is a control with its own `type`.
- `@placeholder` goes on the input, and `@hint` goes under it. `@autocomplete` on the field's
  control is the input's `autocomplete`.

<Example @name="formwright-input" @title="Input" />

```gts
<f.Field @for="username" @label="Username" @placeholder="shadcn" as |field|>
  <field.Control @autocomplete="username" />
</f.Field>
```

### Textarea

- A textarea is `@control="textarea"`. A class or `@rows` on the field's control goes on the
  textarea.

<Example @name="formwright-textarea" @title="Textarea" />

```gts
<f.Field @for="about" @control="textarea" @label="More about you" as |field|>
  <field.Control class="min-h-[120px]" />
</f.Field>
```

### Select

- A select is `@control="select"`, Joinery's [Select](/components/select.md), with the field's
  `@options` as its items (`@storeKey` stores each option's key).
- The control's block writes the items, as upstream's do, with the Select's parts.
- `@layout="joinery-responsive"` sets the label and hint beside it once the group is wide.

<Example @name="formwright-select" @title="Select" />

```gts
<f.Field
  @for="language"
  @control="select"
  @label="Spoken Language"
  @options={{spokenLanguages}}
  @storeKey={{true}}
  @layout="joinery-responsive"
  as |field|
>
  <field.Control class="min-w-[120px]" as |s|>
    <s.Item @value="auto">Auto</s.Item>
    <s.Separator />
    {{#each spokenLanguages as |language|}}
      <s.Item @value={{language.value}}>{{language.label}}</s.Item>
    {{/each}}
  </field.Control>
</f.Field>
```

### Checkbox

- One checkbox is `@control="checkbox"`, which stores `true` or `false`, before its label.
- A set of checkboxes is `@control="checkbox-group"`, which stores the options checked. It is a
  `FieldSet` under a legend, with its checkboxes in a `FieldGroup` with
  `data-slot="checkbox-group"`. Upstream says to write them this way.
- The control's block writes each choice: `option.Title` is the checkbox's label, and
  `option.Description` goes under it. The control keeps the checkbox, its id and its name.

<Example @name="formwright-checkbox" @title="Checkbox" />

```gts
<f.Field
  @for="tasks"
  @control="checkbox-group"
  @label="Tasks"
  @options={{tasks}}
  @storeKey={{true}}
  @layout={{component JoineryFieldLayout legend="label"}}
  as |field|
>
  <field.Control as |option task|>
    <option.Title>{{task.label}}</option.Title>
  </field.Control>
</f.Field>
```

### Radio Group

- A radio group is `@control="radio"`, Joinery's [Radio Group](/components/radio-group.md), in
  a `FieldSet` under a legend.
- `@variant="card"` on its control shows each choice as a card.
- The control's block writes each card: `option.Title` names the radio, and
  `option.Description` goes under it. Put anything else in the card too, such as a Badge.

<Example @name="formwright-radiogroup" @title="Radio Group" />

```gts
<f.Field @for="plan" @control="radio" @label="Plan" @options={{plans}} as |field|>
  <field.Control @variant="card" as |option plan|>
    <option.Title>{{plan.title}}</option.Title>
    <option.Description>{{plan.description}}</option.Description>
  </field.Control>
</f.Field>
```

### Option content in the template

The radio group, checkbox group, combobox and native select controls take a block for the
content of each option. The select control takes one for its items, and the toggle group control
for the content of each toggle. `@options` stays the data. Each control keeps its keyboard, its
ids and the value that it stores.

- A radio group or a checkbox group gives the block `option.Title` and `option.Description`,
  then the option.
- A combobox gives the block the option. The block writes the item. The option's label still
  filters the list, names the item and shows in the input.
- A native select gives the block the option. The block writes the text of the `<option>`, which
  holds text only.

```gts
<f.Field @for="owner" @control="combobox" @options={{people}} @optionLabel="name" as |field|>
  <field.Control as |person|>
    {{person.name}}
    <span class="text-muted-foreground ms-auto">{{person.team}}</span>
  </field.Control>
</f.Field>
```

Without a block, the accessors write each option: `@optionLabel` and `@optionDescription` (or the
option's `label` and `description`).

### Switch

- A switch is `@control="switch"`, which stores `true` or `false`, after its label and hint.

<Example @name="formwright-switch" @title="Switch" />

```gts
<f.Field @for="twoFactor" @control="switch" @label="Multi-factor authentication" />
```

### Complex Forms

Here is an example of a more complex form with multiple fields and validation.

<Example @name="formwright-complex" @title="Complex Form" />

### Password

A password field with a strength meter, from upstream's registry. No docs page shows it. The
field's block reads its value as the user types (`field.value`), for the meter and the list.

<Example @name="formwright-password" @title="Password" />

## Resetting the Form

`<f.Reset>` puts every field back to its first value, or to its last saved value. It uses a
model's `rollback()`, where the model has one. It also clears the errors.

```gts
<f.Reset {{asButton variant="outline"}}>Reset</f.Reset>
```

Upstream's `form.reset()` goes back to its `defaultValues`, also after a submit. Formwright's
reset goes back to the last saved value. Thus, after a submit, it keeps the submitted values.

## Array Fields

A list's items are fields at their index (`emails.0.address`). You add and remove items in the
model as the list changes.

<Example @name="formwright-array" @title="Array Fields" />

### Array Field Structure

Wrap the items in a `FieldSet` with a `FieldLegend` and a `FieldDescription`. Render a field for
each item, with its index as the key, so that each field keeps its path:

```gts
<FieldSet class="gap-4">
  <FieldLegend @variant="label">Email Addresses</FieldLegend>
  <FieldDescription>Add up to 5 email addresses where we can contact you.</FieldDescription>
  <FieldGroup class="gap-4">
    {{#each this.model.emails key="@index" as |_email index|}}
      <f.Field @for={{addressPath index}} @control="email" @layout={{EmailLayout}} />
    {{/each}}
  </FieldGroup>
</FieldSet>
```

A [layout](/formwright/layout.md#your-own-layout) of the example's own sets out each address's
field. It puts the input and error in a `FieldContent`.

### Adding and Removing Items

Replace the model's list with a list of one more or one fewer item. On a reset, `@didReset` puts
the list back:

```ts
append = () => (this.model.emails = [...this.model.emails, { address: '' }])
remove = (index: number) => (this.model.emails = this.model.emails.filter((_, i) => i !== index))
```

### Array Validation

Use Zod's `array` to validate the list and each item. The list's own errors are the form's
errors for `emails`, in `f.state.errors.emails`.

```ts
const formSchema = z.object({
  emails: z
    .array(z.object({ address: z.string().email('Enter a valid email address.') }))
    .min(1, 'Add at least one email address.')
    .max(5, 'You can add up to 5 email addresses.'),
})
```

### A List with f.List

Formwright's `f.List` edits an array of objects. It renders each item as a nested form, with
buttons to add, remove and move the items. Joinery's CSS sets out the list as a `FieldSet`.
Each item is a row: its Fields share the width, and its buttons come after them, in line with
the controls.

<Example @name="formwright-list" @title="List" />

Put `{{asButton}}` on the buttons to make them Joinery Buttons. Use the ghost icon Button for
the buttons of an item, and the outline Button for the add button:

```gts
<f.List @for="items" @add={{newItem}} @legend="Line items" as |l|>
  <l.Item as |item|>
    <item.Field @for="description" @label="Description" />
    <item.Field @for="quantity" @control="number" @label="Quantity" />
    <item.MoveUp {{asButton variant="ghost" size="icon"}}><Icon @icon={{ArrowUp}} /></item.MoveUp>
    <item.MoveDown {{asButton variant="ghost" size="icon"}}><Icon @icon={{ArrowDown}} /></item.MoveDown>
    <item.Remove {{asButton variant="ghost" size="icon"}}><Icon @icon={{Trash2}} /></item.Remove>
  </l.Item>
  <l.Add {{asButton variant="outline" size="sm"}}>Add line item</l.Add>
</f.List>
```

- Without `{{asButton}}`, the buttons look like the outline Button of the style.
- An item takes up to six Fields. A checkbox Field keeps its label beside it.
- The list's own errors are the form's errors for its path, in `f.state.errors.items`.
- Formwright's `ListHarness` (`@list(ItemForm)`) drives the list in a test: `add()`,
  `remove(index)`, `move(from, to)` and `item(index)`.

## Submitting

Upstream's Next.js forms (`form-next-demo`, `form-next-complex`) submit to a server action.
While the action runs, the fields and the button are disabled, and the button shows a Spinner.
When it succeeds, a toast says so. Formwright's `@onSubmit` can return a promise. The form waits
for it, `f.state.isSubmitting` is true in that time, and `f.Submit` is `aria-busy`. Here is
`form-next-demo`, the bug report submitted that way, which empties after the save:

<Example @name="formwright-next-demo" @title="Submitting" />

```gts
<f.Field @for="title" @label="Bug Title" @disabled={{f.state.isSubmitting}} />
<f.Submit {{asButton}} @disabled={{f.state.isSubmitting}}>
  {{#if f.state.isSubmitting}}<Spinner />{{/if}}
  Submit
</f.Submit>
```

Upstream's server checks the schema when the action runs. Formwright checks it before
`@onSubmit`. Thus, an invalid form shows its errors at once and never starts to save.

### A Complex Form, Submitted

`form-next-complex` has the [complex form](#complex-forms)'s fields, but in a card of its own.
The card has no header, and its billing period starts as Monthly. The plan's legend is a
section's legend (FieldLegend's default variant). Its footer is one button at the end. While the
form saves, every field is disabled. After the save, a `Preferences saved` toast says so, and the
form keeps what it saved.

<Example @name="formwright-next-complex" @title="Complex Form, submitted" />

```gts
onSubmit = async () => {
  await savePreferences()
  toast.success('Preferences saved', { description: 'Your subscription plan has been updated.' })
}
```

## Accessibility

- Each control gets its name from its field's label (`for` and `id`). A group control's
  `FieldSet` gets its name from its legend. A `<label>` cannot name a slider's thumbs, so they
  get their names from the label (`aria-label`).
- A field's hint describes its control (`aria-describedby`). While the field is invalid, its
  errors also describe the control. The control is `aria-invalid`, and the errors are
  `role="alert"`, so assistive technology announces them as they appear. On a slider, each thumb
  has the description and `aria-invalid`, because the thumbs take the focus.
- After a failed submit, focus moves to the first invalid control.
- Upstream's array example has no labels on its inputs. This example names them,
  `Email address 1`. Its toast's values scroll from the keyboard (`tabindex="0"`), and
  upstream's values do not.
- A chosen choice card's description is upstream's `--muted-foreground` on the card's 5%
  `--primary` tint. Its contrast is about 4.3:1, under the 4.5:1 that WCAG AA asks of its text.
  Joinery keeps upstream's colours. To meet AA, darken the description in your CSS:

  ```css
  [data-slot='field-label']:has([aria-checked='true']) [data-slot='field-description'] {
    color: var(--foreground);
  }
  ```

## Testing

Each example's Test tab drives it with Formwright's `FormHarness` and Joinery's field harnesses
(see [Testing](/formwright/testing.md)).

## Upstream

[ui.shadcn.com/docs/forms](https://ui.shadcn.com/docs/forms), from
`apps/v4/content/docs/forms` and `apps/v4/registry/new-york-v4/examples/form-*` at
shadcn-ui/ui@8ab2771.

These examples are not in the [parity](https://github.com/ember-workbench/ember-joinery/blob/main/CONTRIBUTING.md#parity)
comparison, and Joinery 1.0 ships without it. It is the one gap that the 1.0 parity audit leaves
open. Upstream's form examples are new-york-v4 registry examples on the `docs/forms` pages.
`upstream/inventory.json` and the parity reference app have a smaller scope. They cover only the
component pages' examples (`examples/radix`, in a radix style) and the charts gallery. Thus,
there is nothing to map these examples to.

A comparison needs two changes. The inventory and the reference app must take the `docs/forms`
examples and their new-york-v4 style. They already do this for the charts. The reference app must
also render each library's form (React Hook Form, TanStack Form, Formisch and Next.js's
`<Form>`).

The plan records the gap as work for after 1.0. Until then, the upstream watch reports any change
to the `docs/forms` pages or the `form-*` examples. Thus, a change upstream still reaches these
forms.
