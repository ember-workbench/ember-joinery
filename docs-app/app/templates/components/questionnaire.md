# Questionnaire

A multi-step questionnaire with single-choice, multiple-choice, freeform, and skippable questions.

<Example @name="questionnaire-demo" @title="Questionnaire" @align="end" />

## Installation

```bash
pnpm add @ember-joinery/ember
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add questionnaire
```

It also copies the components that it uses: Button and Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { Questionnaire } from '@ember-joinery/ember'
```

Its behaviour is the primitives' headless [Questionnaire](/primitives/questionnaire.md), as
upstream's comes from `@shadcn/react`.

## Usage

Write each item in the template. Each `q.Item` gives its name, `@required` and `@disabled`, and
each `i.Choice` gives a fixed answer. The questionnaire reads them before it renders, so progress,
actions and shortcuts are right from the first render.

```gts
<Questionnaire @onSubmit={{handleSubmit}} as |q|>
  <q.Progress />
  <q.Item @name="direction" @required={{true}} as |i|>
    <i.Title>What should we prototype next?</i.Title>
    <i.Description>Choose a direction or write your own.</i.Description>
    <i.Choices>
      <i.Choice @value="delegation">
        <span class="font-medium">Delegation</span>
        <span class="text-muted-foreground">Show how work moves to a specialist.</span>
      </i.Choice>
      <i.Choice @value="questions">
        <span class="font-medium">Question prompts</span>
        <span class="text-muted-foreground">Show choices while the interface waits.</span>
      </i.Choice>
      <i.Choice @value="both">Both together</i.Choice>
      <i.Input aria-label="Another answer" placeholder="Type another answer…" />
    </i.Choices>
    <i.Error />
  </q.Item>
  <q.Item @name="detail" as |i|>
    <i.Title>How much detail should it include?</i.Title>
    <i.Description>Skip this if you are not sure yet.</i.Description>
    <i.Choices>
      <i.Choice @value="focused">Focused</i.Choice>
      <i.Choice @value="complete">Complete flow</i.Choice>
    </i.Choices>
    <i.Error />
  </q.Item>
  <q.Actions>
    <q.Previous />
    <q.Skip />
    <q.Next />
    <q.Submit />
  </q.Actions>
</Questionnaire>
```

The questionnaire renders its block two times. The first time, outside the page, the items only
declare themselves. Do not make an item depend on the active item: the questionnaire hides the
items that are not active.

```ts
function handleSubmit(event: SubmitEvent) {
  event.preventDefault()
  const answers = new FormData(event.currentTarget as HTMLFormElement)
  // answers.get('direction'), answers.getAll(…) for multiple items.
}
```

### The items as data (upstream shape)

shadcn's `Questionnaire` takes the collection as `items`. Joinery's takes it as `@items`. When you
give it, it is the source: the questionnaire uses it, and not the items of the block. Use it when
the questions come from data, and map the collection into the parts.

```ts
const items = [
  {
    name: 'direction',
    required: true,
    prompt: 'What should we prototype next?',
    choices: [
      { value: 'delegation', label: 'Delegation' },
      { value: 'questions', label: 'Question prompts' },
    ],
  },
  {
    name: 'detail',
    prompt: 'How much detail should it include?',
    choices: [
      { value: 'focused', label: 'Focused' },
      { value: 'complete', label: 'Complete flow' },
    ],
  },
]
```

```gts
<Questionnaire @items={{items}} @onSubmit={{handleSubmit}} as |q|>
  <q.Progress />
  {{#each items as |question|}}
    <q.Item @name={{question.name}} @required={{question.required}} as |i|>
      <i.Title>{{question.prompt}}</i.Title>
      <i.Choices>
        {{#each question.choices as |choice|}}
          <i.Choice @value={{choice.value}}>{{choice.label}}</i.Choice>
        {{/each}}
      </i.Choices>
      <i.Error />
    </q.Item>
  {{/each}}
  <q.Actions><q.Previous /><q.Skip /><q.Next /><q.Submit /></q.Actions>
</Questionnaire>
```

The [Conditional Items](#conditional-items) example gives `@items`.

## Composition

```text
Questionnaire
├── q.Progress
├── q.Item
│   ├── i.Title
│   ├── i.Description
│   ├── i.Choices
│   │   ├── i.Choice
│   │   └── i.Input
│   └── i.Error
└── q.Actions
    ├── q.Previous
    ├── q.Skip
    ├── q.Next
    └── q.Submit
```

Questionnaire owns the ordered items, active item, answer state, validation, progress, and
navigation. The containing page, card, dialog, or drawer owns close and cancellation behavior,
persistence, transport, and branching.

## Server Rendering

A server render (FastBoot) has no `document`, so the items cannot declare themselves there. Pass
`@items`, so that the questionnaire knows the active item, progress, actions and answer shortcuts
before the items render. Without it, the questionnaire steps through the rendered items in
document order, after they render.

## Multiple Selection

Use `@multiple` for an item that accepts more than one fixed answer.

<Example @name="questionnaire-multiple" @title="Multiple Selection" @align="end" />

## Freeform Answer

Compose `i.Input` with fixed choices when the user can provide another answer.

<Example @name="questionnaire-freeform" @title="Freeform Answer" @align="end" />

## Explicit Skip

Add `q.Skip` when the user can choose to leave an optional item unanswered.

<Example @name="questionnaire-skip" @title="Explicit Skip" @align="end" />

## Shortcuts

Assign a letter or number key to each answer with `@shortcuts`.

<Example @name="questionnaire-shortcuts" @title="Shortcuts" @align="end" />

## Custom Validation

Combine controlled navigation with an external schema, such as Zod. Then you can return to an
invalid item and show its error. Upstream's example checks the answers with a Zod schema. The
guide has no Zod, so the guide's example writes the same rules itself.

<Example @name="questionnaire-validation" @title="Custom Validation" @align="end" />

## Controlled

Control the active item from host state, for example to return to an invalid step.

<Example @name="questionnaire-controlled" @title="Controlled" @align="end" />

## Resume

Restore a saved active item and default answers. Then reset changes back to that saved state.

<Example @name="questionnaire-resume" @title="Resume" @align="end" />

## Conditional Items

Disable items that do not apply to the user's earlier answers. This example gives the collection
as `@items`, as upstream's does (see [The items as data](#the-items-as-data-upstream-shape)).

<Example @name="questionnaire-conditional" @title="Conditional Items" @align="end" />

## Navigation State

Read item status to opt into disabled navigation and custom action styling.

<Example @name="questionnaire-navigation-state" @title="Navigation State" @align="end" />

## Custom Progress

Give `q.Progress` a block to build a custom progress indicator from where the questionnaire is
(upstream's `render` prop).

<Example @name="questionnaire-progress" @title="Custom Progress" @align="end" />

## Animated Items

Animate the active item, and keep progress and navigation stationary.

<Example @name="questionnaire-animated" @title="Animated Items" @align="end" />

## Card

Compose Questionnaire with Card slots, and keep the question title and description semantic.
Put `{{i.title}}` on the card's title (upstream's `render={<CardTitle />}`), and
`aria-labelledby` on the item.

<Example @name="questionnaire-card" @title="Card" @align="end" />

## Dialog

Compose Questionnaire inside a Dialog, and keep cancellation and dismissal host-owned. The
dialog's title and description take the questionnaire's parts (`{{i.title}}`, `{{i.description}}`)
in the active item only. Upstream renders them in every item. Then two elements have the dialog's
title id, and the first question names the dialog, whichever question shows.

<Example @name="questionnaire-dialog" @title="Dialog" @align="end" />

## Accessibility

`q.Item` renders a `fieldset`, and `i.Title` renders its `legend`. The questionnaire associates
descriptions and active errors with the current item. Invalid items and answer controls expose
`aria-invalid`.

Fixed choices keep native radio and checkbox behavior. Progress is a named progressbar.
Navigation uses real buttons. Inactive items and actions are hidden and inert. Successful
navigation focuses the newly active item. Failed validation focuses an available answer control.

Always give `i.Input` an accessible name with a visible label, `aria-label`, or
`aria-labelledby`. A placeholder is not a label. A title of your own (`{{i.title}}` on a card's
title) is not the fieldset's legend. So name the item with `aria-labelledby`.

## Keyboard interactions

| Key                           | What it does                                                                        |
| ----------------------------- | ----------------------------------------------------------------------------------- |
| `Tab`                         | Moves through the answers and the buttons that show                                 |
| `ArrowDown`, `ArrowUp`        | Moves to the next or previous answer, wrapping; a radio picks itself                |
| `Space`                       | Checks the focused radio, or toggles the focused checkbox                           |
| `Enter`                       | On a checked or filled answer, confirms the item: moves on, or on the last, submits |
| `Meta+Enter`, `Control+Enter` | Confirms the item from anywhere in it                                               |
| `ArrowLeft`                   | Goes back an item (from anywhere but a text field or a radio)                       |
| `ArrowRight`                  | Moves on, once the item is answered or skipped                                      |
| `A`–`Z`, `1`–`9`              | With `@shortcuts`, picks the answer with that key                                   |

Between two radios, the browser's own arrow keys move and pick. In a freeform answer with text,
the arrow keys move the caret. Right to left, `ArrowRight` goes back and `ArrowLeft` moves on.
Each item and answer lists the keys it answers to in `aria-keyshortcuts`.

## API Reference

The behaviour comes from the primitives' [Questionnaire](/primitives/questionnaire.md). The
styled parts take the same arguments. The navigation buttons also take Button's `@size` and
`@variant`. `q.Actions` is a styled-only layout helper. Every part takes `@as`, the tag to render
instead of its own (upstream's `render`). The parts that you would put on your own element also
have a modifier.

### Questionnaire

A native `<form>` (with `novalidate`), so you can read the answers with `FormData`.

| Argument        | Type                            | Default   | What it does                                                    |
| --------------- | ------------------------------- | --------- | --------------------------------------------------------------- |
| `@items`        | `QuestionnaireItemDefinition[]` | the block | The items in order: `name`, `required`, `disabled`, `choices`   |
| `@item`         | `string`                        |           | The active item, controlled. Pass `@onItemChange` too           |
| `@defaultItem`  | `string`                        | the first | The item it starts on                                           |
| `@onItemChange` | `(item: string) => void`        |           | Called with each item it moves to                               |
| `@shortcuts`    | `"letters" \| "numbers"`        |           | Keys that pick fixed answers                                    |
| `@noValidate`   | `boolean`                       | `true`    | `false` turns on the browser's own validation of filled answers |
| `@onSubmit`     | `(event: SubmitEvent) => void`  |           | Called when every item is valid and the form submits            |
| `@onReset`      | `(event: Event) => void`        |           | Called on a reset, before the answers go back to their defaults |
| `@name`         | `string`                        |           | Its name, for `QuestionnaireHarness`                            |
| `@as`           | `string`                        | `form`    | The tag to render. Keep it a form: it submits and resets as one |

It yields `Progress`, `Item`, `Actions`, `Previous`, `Skip`, `Next`, `Submit`, the `actions`,
`previous`, `skip`, `next` and `submit` modifiers, and `activeItem`, `current`, `total`, `first`
and `last`. The form has `data-current`, `data-total`, `data-first`, `data-last` and
`data-shortcuts`.

If `@item` (or `@defaultItem`) names an unknown or now-disabled item, the questionnaire moves to
the first item. It calls `@onItemChange` with that item, as upstream does, so a host that controls
`@item` follows. Without `@items`, the items of the block give the same definitions, in template
order. In development, it also warns where `@items` and the rendered items differ, as upstream
does. It warns about a name defined twice and an unknown `@defaultItem`. It also warns
about an item or a choice on one side only, and about mismatched choice shortcuts.

### Progress

A live `div` (`aria-live="polite"`) with `role="progressbar"`, `aria-valuenow` and the related
attributes, in small muted figures. It reads `Question 2 of 3`. A block replaces what it shows,
and gets `current`, `total`, `first` and `last`. `@label` names it (default
`Questionnaire progress`). `@formatValue` writes its words (`(current, total) => string`). `@as`
changes its tag.

### Item

| Argument          | Type                                        | Default    | What it does                                                       |
| ----------------- | ------------------------------------------- | ---------- | ------------------------------------------------------------------ |
| `@name`           | `string`                                    |            | Its answers' name in the form, and the item's in `@items`, `@item` |
| `@required`       | `boolean`                                   | `false`    | Whether it must be answered; it cannot be skipped                  |
| `@multiple`       | `boolean`                                   | `false`    | Whether it takes several fixed answers (checkboxes)                |
| `@disabled`       | `boolean`                                   | `false`    | Whether it does not apply: passed over and not submitted           |
| `@invalid`        | `boolean`                                   | `false`    | Whether your own validation found it invalid                       |
| `@onStatusChange` | `(status: QuestionnaireItemStatus) => void` |            | Called as it becomes `unanswered`, `answered` or `skipped`         |
| `@as`             | `string`                                    | `fieldset` | The tag to render                                                  |

A `fieldset`, hidden and inert unless active, with `data-active`, `data-status`, `data-required`,
`data-multiple`, `data-invalid` and `data-disabled`. Its `aria-describedby` names its
descriptions, then its error while it is invalid. Its `aria-keyshortcuts` lists the keys that it
answers to. Both keep your own values (`<q.Item aria-describedby="hint">`), as upstream merges
them. Your ids come after the item's, and your keys before its own. It yields `Title`,
`Description`, `Choices`, `Choice`, `ChoiceDescription`, `Input` and `Error`, the `title` and
`description` modifiers for your own elements, and `name`, `status`, `isActive` and `isInvalid`.

`Title` (a `legend`), `Description` (a `p`) and `Choices` (a `div`) take `@as`, the tag to
render instead.

An optional item that is unanswered is not valid either. To leave it, the user must answer it or
skip it. So its error says `Choose an answer or skip this question.`

### Choice

A `<label>` around a radio (a checkbox in a `@multiple` item), so the whole row picks it. Its
block is its text. `i.ChoiceDescription` is a second, muted line.

| Argument           | Type                                       | What it does                                 |
| ------------------ | ------------------------------------------ | -------------------------------------------- |
| `@value`           | `string`                                   | The value it submits                         |
| `@checked`         | `boolean`                                  | Whether it is checked, controlled            |
| `@defaultChecked`  | `boolean`                                  | Whether it starts checked                    |
| `@disabled`        | `boolean`                                  | Whether it cannot be chosen                  |
| `@onCheckedChange` | `(checked: boolean, event: Event) => void` | Called as it changes (upstream's `onChange`) |
| `@as`              | `string`                                   | The tag to render. Default `label`           |

It has `data-checked` or `data-unchecked`, `data-type`, `data-shortcut` and `data-invalid`.

### Input

A text `<input>` for another answer. It takes `@value`, `@defaultValue`, `@onValueChange` and
`@disabled`. A `type` attribute sets another kind of text, and `@as` sets another tag (a custom
element of yours). Pass `@value` with `@onValueChange` to control its text. It is the
item's answer while it has text and was the last answer given. Only then does it have the item's
`name` and belong to the form.

### Error

A `p`, hidden until the item is invalid, then an alert the item's `aria-describedby` names. Its
text is the block, else `@message`, else `Choose an answer to continue.` (or, for an optional
item, `Choose an answer or skip this question.`). `@as` changes its tag.

### Previous, Skip, Next and Submit

Buttons that look like Buttons. `@variant` defaults to `outline` for Previous and Skip, and to
`default` for Next and Submit. `@size` defaults to `default`. Each shows only where it applies,
and is hidden and inert otherwise.

`@disabled` disables one. `@label` or a block replaces its text (default `Previous`, `Skip`,
`Next`, `Submit`), and `@as` its tag. Each has `data-status` (the active item's), and
`data-visible` or `data-hidden`. Next and Submit also have `aria-keyshortcuts="Enter"`.

Use the questionnaire's `previous`, `skip`, `next` or `submit` modifier to make your own element
or component one of them. It gets that button's look and behaviour. The modifier takes `disabled`,
`variant` and `size`: `<LinkTo {{q.previous}}>`, `<span {{q.next variant="secondary"}}>`.

### Data attributes

| Part        | `class`                                                                        | `data-slot`                 | `data-test-jn-part`                  |
| ----------- | ------------------------------------------------------------------------------ | --------------------------- | ------------------------------------ |
| Root        | `jn-questionnaire`                                                             | `questionnaire`             | (`data-test-jn="questionnaire"`)     |
| Progress    | `jn-questionnaire-progress`                                                    | `questionnaire-progress`    | `progress`                           |
| Item        | `jn-questionnaire-item`                                                        | `questionnaire-item`        | `item` (value: `@name`)              |
| Title       | `jn-questionnaire-title jn-font-heading`                                       | `questionnaire-title`       | `title`                              |
| Description | `jn-questionnaire-description`                                                 | `questionnaire-description` | `description`                        |
| Choices     | `jn-questionnaire-choices group/questionnaire-choices`                         | `questionnaire-choices`     | `choices`                            |
| Choice      | `jn-questionnaire-choice group/questionnaire-choice`                           | `questionnaire-choice`      | `choice` (value: `@value`)           |
| Input       | `jn-questionnaire-input`                                                       | `questionnaire-input`       | `input`                              |
| Error       | `jn-questionnaire-error`                                                       | `questionnaire-error`       | `error`                              |
| Actions     | `jn-questionnaire-actions`                                                     | `questionnaire-actions`     | `actions`                            |
| Previous…   | the Button's, and `jn-questionnaire-previous` (or `-skip`, `-next`, `-submit`) | `questionnaire-previous`…   | `previous`, `skip`, `next`, `submit` |

## Testing

`QuestionnaireHarness` from `@ember-joinery/test-support` drives a questionnaire, styled or
headless. Its methods take an item's `@name`, and default to the active item:

```ts
import { QuestionnaireHarness } from '@ember-joinery/test-support'

const plan = new QuestionnaireHarness('plan') // <Questionnaire @name="plan">
await plan.choose('tool-calls')
await plan.next()
await plan.read('activeItem').should.equal('signals')
await plan.read('progressText').should.equal('Question 2 of 3')
```

| `QuestionnaireHarness`                                                 | What it is                                                    |
| ---------------------------------------------------------------------- | ------------------------------------------------------------- |
| `form`, `formData`                                                     | The form, and what it would submit                            |
| `itemNames`, `activeItem`, `item(name)`                                | The items, the one that shows, and an item's fieldset         |
| `status(name)`, `isInvalid`, `isRequired`, `isMultiple`, `isDisabled`  | An item's state                                               |
| `title`, `description`, `describedBy`, `error`                         | An item's question, description, `aria-describedby` and error |
| `choices`, `checked`, `isChecked(value)`, `shortcut(value)`            | An item's fixed answers                                       |
| `choice(value)`, `choiceInput(value)`, `choiceLabel(value)`, `input()` | The answer controls                                           |
| `progress`, `progressText`, `current`, `total`                         | Where it is                                                   |
| `button(kind)`, `canGoBack`, `canSkip`, `canGoNext`, `canSubmit`       | The navigation buttons that show                              |
| `isFocused`, `isItemFocused`                                           | Whether focus is in an item, or on its fieldset               |
| `choose(value)`, `fillIn(text)`, `focusChoice(value)`                  | Answers, as a reader does                                     |
| `next()`, `previous()`, `skip()`, `submit()`, `press(key)`             | Moves, with the buttons or the keyboard                       |

## Upstream

shadcn/ui's [Questionnaire](https://ui.shadcn.com/docs/components/radix/questionnaire), from
`apps/v4/registry/bases/radix/ui/questionnaire.tsx` (and `@shadcn/react`'s
`packages/react/src/questionnaire`) at shadcn-ui/ui@8ab2771, shown in the Nova style.
