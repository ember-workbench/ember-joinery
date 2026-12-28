---
name: joinery
description: Build Ember UI with Joinery (shadcn/ui for Ember) — its components, CSS and themes, application shells, the `ember-joinery add` copy CLI, the Formwright bridge — and test it with the @ember-joinery/test-support harnesses and the .should matchers. Use when you add or change a screen, a demo, a story or a component in an Ember app, or a test of one.
---

# Joinery

Joinery is shadcn/ui for Ember. Each component is a `.gts` template-tag component with yielded
parts, typed `@variant` and `@size` arguments, and a test harness. The CSS ships compiled, so
Tailwind is optional.

Guide: https://ember-workbench.dev/ember-joinery/guide/

## Install

```bash
pnpm add @ember-joinery/ember lucide @switchyard-ts/core @switchyard-ts/ember @real-enums/core
pnpm add --save-dev @ember-joinery/test-support @harnessed-ts/should
```

Import the theme tokens and the CSS one time, in `app/app.ts`:

```ts
import '@ember-joinery/ember/tokens.css'
import '@ember-joinery/ember/joinery.css'
```

A classic ember-cli app also needs `ember-auto-import` 2 and `ember-template-imports`. For
Tailwind, a theme or dark mode, read
https://ember-workbench.dev/ember-joinery/guide/getting-started/installation.md and
https://ember-workbench.dev/ember-joinery/guide/getting-started/theming.md.

## Use a component

```gts
import { on } from '@ember/modifier'
import { Button, Dialog, Field, Input, Label } from '@ember-joinery/ember'

<template>
  <Dialog @name="edit-profile" as |d|>
    <Button @variant="outline" {{d.trigger}}>Edit profile</Button>
    <d.Content>
      <d.Header>
        <d.Title>Edit profile</d.Title>
      </d.Header>
      <Field>
        <Label for="name">Name</Label>
        <Input id="name" @name="name" @value={{this.name}} @onValueChange={{this.setName}} />
      </Field>
      <d.Footer>
        <Button @variant="outline" {{d.close}}>Cancel</Button>
        <Button @name="save" {{on "click" this.save}}>Save changes</Button>
      </d.Footer>
    </d.Content>
  </Dialog>
</template>
```

- A component is uncontrolled by default. To control it, give the state and its callback
  (`@open` and `@onOpenChange`).
- Give `@name` to a component that a test must find.
- The template is the configuration: a data table declares its columns with `<t.Column>`, and a
  chart its series with `<chart.Series>`.
- Each component and its examples: https://ember-workbench.dev/ember-joinery/guide/components/index.md.

## Copy a component

To change the markup or the behaviour of a component, copy its source into the app:

```bash
npx ember-joinery add dialog              # writes app/joinery/ and joinery.json
npx ember-joinery add dialog --diff       # later: your copy against the new version
npx ember-joinery add dialog --overwrite  # take the new version
```

Commit `joinery.json` with the copies. A copy keeps the CSS and the `data-test-jn-*` attributes,
so the harnesses still drive it. See
https://ember-workbench.dev/ember-joinery/guide/getting-started/copy.md.

## Shells

A shell is a full application layout (web, macOS, iPadOS, iOS). No package exports the shells.
Copy the files and the test of a shell from its guide page. Start at
https://ember-workbench.dev/ember-joinery/guide/shells/index.md.

## Forms

Build a form with Formwright, through `@ember-joinery/formwright`. Call `setupJoineryForms()`
one time, at boot:

```ts
import { setupJoineryForms } from '@ember-joinery/formwright'

setupJoineryForms()
```

Then `<f.Field @control="select">` renders the Joinery control, and `{{asButton}}` from
`@ember-joinery/ember` gives `f.Submit` the Joinery Button. See
https://ember-workbench.dev/ember-joinery/guide/formwright/index.md.

## Tests

Use the harnesses of `@ember-joinery/test-support` and the `.should` matchers of
`@harnessed-ts/should`. Import `@harnessed-ts/should/register` one time, at the top of
`tests/test-helper.ts`. Await each `should`.

```ts
import { ButtonHarness, DialogHarness, InputHarness, child } from '@ember-joinery/test-support'

class EditProfile extends DialogHarness {
  static named = 'edit-profile'

  @child(InputHarness, 'name') declare name: InputHarness
  @child(ButtonHarness, 'save') declare save: ButtonHarness
}

const dialog = new EditProfile()
await dialog.open()
await dialog.name.fillIn('Ada')
await dialog.save.click()
await dialog.read('isOpen').should.be.false()
await dialog.isFocusedAt('trigger').should.be.true()
```

- Find a component by its `@name` (`new DialogHarness('edit-profile')`), by `{ index }`, or
  `within` another harness.
- Read state with `read(key)`, `textOf()`, `attributeOf()` and `isFocusedAt()`. For a value that
  is not on the page, use `the(value).should`.
- Do not query the DOM, and do not use `click` or `fillIn` on a selector. If no harness drives a
  part, write one: extend `Harness` and set `static component`.
- End each component test with an axe audit (`a11yAudit()`). See
  https://ember-workbench.dev/ember-joinery/guide/accessibility/testing.md.

Pages: https://ember-workbench.dev/ember-joinery/guide/getting-started/testing.md and
https://ember-workbench.dev/ember-joinery/guide/reference/test-support.md.

## Workbench rules

- **Tests:** a component, integration or acceptance test uses a Harnessed harness and the
  `@harnessed-ts/should` matchers. Plain logic with no UI can use the assertions of the test
  runner.
- **UI:** a screen, a demo, a story or a guide example uses Joinery components. Do not write a
  raw `<button>`, `<input>`, `<select>` or `<table>` in an Ember template.
- **Forms:** use Formwright (`@ember-joinery/formwright`), not a hand-made form.
- **Data:** a list or a table of records uses Lattice (`@ember-lattice/ember`).
- **Closed sets:** a closed set of string values in Ember code (a status, a mode, a tab) is a Real
  Enums class from `@real-enums/core`, not a string union.
