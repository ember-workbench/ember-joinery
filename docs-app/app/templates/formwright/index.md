# Formwright

shadcn's forms use a form library: React Hook Form, TanStack Form or Formisch. The
[Field](/components/field.md) component sets out each field. Joinery's forms use
[Formwright](https://ember-workbench.dev/ember-formwright/), through `@ember-joinery/formwright`.
Joinery's inputs are Formwright controls, and a field layout sets out each field in shadcn's
Field anatomy. Joinery's harnesses build on Formwright's own harnesses.

<Example @name="formwright-demo" @title="Bug Report" />

## Installation

```bash
pnpm add @ember-joinery/formwright @ember-joinery/ember @ember-formwright/ember
pnpm add -D @ember-formwright/test-support @ember-joinery/test-support
```

`@ember-formwright/ember` and `@ember-joinery/ember` are peers, so the app has one copy of each.
Thus, Formwright keeps its controls and layouts in one registry, and Joinery's CSS styles every
field. The package ships no CSS of its own. Joinery's `joinery.css` (or any of its styles) styles
its fields, as it does every component.

Set it up once, at boot, in `app.ts`:

```ts
import { setupJoineryForms } from '@ember-joinery/formwright'

setupJoineryForms()
```

That call registers every [control](/formwright/controls.md) and [layout](/formwright/layout.md).
It also makes Joinery's layout the layout that every field uses. Formwright's own names (`input`,
`select`, `radio`, `checkbox`…) then render Joinery's components. Thus, an app's existing
Formwright form gets Joinery's look with no change to its templates.

The form's tests can need a change. Formwright's harnesses for a native select, radio, checkbox or
range cannot drive Joinery's controls.
[Testing](/formwright/testing.md#moving-from-formwrights-harnesses) lists the harness that
replaces each.

## Usage

```gts
import { Form } from '@ember-formwright/ember'
import { FieldGroup, asButton } from '@ember-joinery/ember'
import * as z from 'zod'

const schema = z.object({
  name: z.string().min(1, 'Enter your name.'),
  language: z.string().min(1, 'Choose a language.'),
})

<template>
  <Form @model={{@profile}} @validator={{schema}} @onSubmit={{@save}} as |f|>
    <FieldGroup>
      <f.Field @for="name" @label="Name" @hint="Your public display name." />
      <f.Field @for="language" @control="select" @label="Language" @options={{@languages}} />
      <f.Field @for="newsletter" @control="switch" @label="Send me the newsletter" />
    </FieldGroup>
    <f.Submit {{asButton}}>Save</f.Submit>
  </Form>
</template>
```

Formwright does the form's work. It reads and writes the model. It validates the model with any
[Standard Schema](https://standardschema.dev) (zod, valibot…) or a function. It shows each
field's errors after a submit and while the user fixes them. It keeps the field's ids, labels and
`aria-*` in step, and it resets the form.

Joinery draws the form. Each field is a `Field` with its `FieldLabel`, `FieldDescription` and
`FieldError`. Each control is the Joinery component of that name.
Formwright's `f.Submit`, `f.Reset` and `f.Button` take Joinery's Button with `{{asButton}}`.

The [Forms](/formwright/forms.md) page builds every one of shadcn's form examples this way.
Upstream writes most of its forms once for each form library (React Hook Form, TanStack Form and
Formisch). Here, each of those forms is one example. Upstream's two Next.js forms are also one
example each.

<SectionList @section="formwright" />
