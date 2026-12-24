# Field Layout

`JoineryFieldLayout` is a Formwright field layout that sets out each field as shadcn's
[Field](/components/field.md). Each field is a `Field` (`role="group"`, `data-slot="field"`,
`data-orientation`, `data-invalid`, `data-disabled`). It holds a `FieldLabel`, the control, a
`FieldDescription` (the field's `@hint`) and a `FieldError` (its errors, if any). A group control
(`radio`, `checkbox-group`, `toggle-group`) is a `FieldSet` under a `FieldLegend`.

Formwright's parts keep their own ids, `aria-*` and `data-test-fw-*` attributes. Thus,
Formwright's harnesses read the field as they always do. The layout adds Joinery's classes,
`data-slot`s and `data-test-jn-*` to the parts.

## Orientation

Each control has the orientation that upstream's examples give it. A checkbox comes before its
label. A switch and a toggle come after their label and hint (in a `FieldContent`). The other
controls are stacked. A form's or a field's `@layout` picks a different layout:

| `@layout`            | Sets each field                                                         |
| -------------------- | ----------------------------------------------------------------------- |
| `joinery`            | in its control's orientation (the default, after `setupJoineryForms()`) |
| `joinery-vertical`   | stacked                                                                 |
| `joinery-horizontal` | its label, hint and errors in a `FieldContent`, beside the control      |
| `joinery-responsive` | stacked until its `FieldGroup` is 28rem wide, then side by side         |

`@layout` on a `<Form>` applies to its fields and its nested forms. On an `<f.Field>`, it applies
to that field. For a field's own options, give them to the layout component:

```gts
import { JoineryFieldLayout } from '@ember-joinery/formwright'

<f.Field
  @for="tasks"
  @control="checkbox-group"
  @label="Tasks"
  @layout={{component JoineryFieldLayout legend="label"}}
/>
```

| Argument        | What it does                                                                                     |
| --------------- | ------------------------------------------------------------------------------------------------ |
| `@orientation`  | `vertical`, `horizontal` or `responsive`, as above                                               |
| `@controlFirst` | In a horizontal field, the control before its label (a checkbox's default) or after (the rest's) |
| `@legend`       | A group's legend, as FieldLegend's `@variant`: `legend` (the default) or `label`                 |
| `@labelClass`   | Classes for the label or legend, as upstream gives a checkbox's label `font-normal`              |

The [Select](/formwright/forms.md#select) example is responsive, the [Switch](/formwright/forms.md#switch)
example horizontal, and the [Checkbox](/formwright/forms.md#checkbox) example's group has a
`label` legend.

## Your own layout

A layout is a component. It places the parts that Formwright gives it (`@parts.Label`, `Hint`,
`Control`, `Errors`, `Group`). It reads the field's state (`@field.isInvalid`,
`@field.disabled`, `@field.controlName`). Joinery's part modifiers draw each part in shadcn's
anatomy. `asFieldErrors` makes the error region a `FieldError`:

```gts
import type { TOC } from '@ember/component/template-only'
import type { FieldLayoutSignature } from '@ember-formwright/ember'
import { asField, asFieldContent } from '@ember-joinery/ember'
import { asFieldErrors } from '@ember-joinery/formwright'

const EmailLayout: TOC<FieldLayoutSignature> = <template>
  <div {{asField orientation="horizontal" invalid=@field.isInvalid}}>
    <div {{asFieldContent}}>
      <@parts.Control as |control|>{{yield control}}</@parts.Control>
      {{#if @field.isInvalid}}
        <@parts.Errors {{asFieldErrors}} />
      {{/if}}
    </div>
  </div>
</template>
```

The [Array Fields](/formwright/forms.md#array-fields) example sets out each address with that
layout. Render the errors only while the field is invalid, as `JoineryFieldLayout` does. An empty
region would take a place in the field and change its description's spacing.

## How it fits

Formwright wraps each field in a `div.fw-field` and each control in a `div.fw-control-area`.
Upstream's Field has no such boxes. Joinery's CSS (`formwright.css` in `joinery.css`) takes both
out of the box tree (`display: contents`). The exception is a control in a callout, which is a
popover.

The CSS also restates the Field's rules for the elements directly inside it, one wrapper down. A
vertical field stretches its control, and a responsive field sizes it to its content when wide. A
checkbox beside a `FieldContent` comes down a pixel, and a `FieldSet` of checkboxes or radios
sets them closer. Thus, a field looks as upstream's does in every style.

Formwright's inline and confirm modes (`@inline`, `@requireConfirm`) keep Formwright's own markup
for the value shown and the ✔ and ✘ buttons. Joinery does not style this markup. An inline form's
callout (`@callout`) is a popover. In it, the controls with floating parts of their own (Select,
Combobox, Date Picker) need nothing of Formwright's `@callout`. Their lists and calendar open in the
top layer above the callout, as popovers inside it. Thus, a pick in them leaves the callout open.

## API Reference

| Export                                                                  | What it is                                                                          |
| ----------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| `JoineryFieldLayout`                                                    | The layout, with the arguments above                                                |
| `VerticalFieldLayout`, `HorizontalFieldLayout`, `ResponsiveFieldLayout` | The layout in one orientation, whatever the control                                 |
| `registerJoineryLayouts()`                                              | Registers `joinery`, `joinery-vertical`, `joinery-horizontal`, `joinery-responsive` |
| `setupJoineryForms(options?)`                                           | Registers every control and layout, and makes `joinery` the default                 |
| `asFieldErrors`                                                         | Makes a layout's `@parts.Errors` shadcn's FieldError                                |

## Upstream

shadcn's [Field](https://ui.shadcn.com/docs/components/radix/field), as its form guides write it
by hand around each control.
