# Hide Others

Hides everything on the page except the elements that you name, as the aria-hidden package does
for Radix. `hideOthers` hides it from assistive technology. `inertOthers` hides it from
everyone, as a modal `<dialog>` does. A modal [Dialog](/primitives/dialog.md) makes the page
behind it inert this way.

<Example @name="hide-others-spotlight" @title="One card in the spotlight" />

## Usage

```gts
import { modifier } from 'ember-modifier'
import { inertOthers } from '@ember-joinery/primitives/hide-others'

const spotlight = modifier(element => inertOthers(element))

<template>
  <section {{spotlight}}>…</section>
</template>
```

Both take an element or a list of them, and return the function that puts everything back:

```ts
import { hideOthers, inertOthers } from '@ember-joinery/primitives/hide-others'

const undo = inertOthers([dialog, overlay])
undo()
```

- **What they change**: every element in `<body>` that is not a target, not inside a target and
  not above one. They walk down from `<body>`. At each level, they mark the children that hold
  no target. Thus the ancestors of the targets stay as they are.
- **`hideOthers`** sets `aria-hidden="true"` (and `data-aria-hidden`). Hidden elements can
  still take focus, so keep focus inside the targets ([`focusScope`](/primitives/focus-scope.md)).
- **`inertOthers`** sets `inert` (and `data-inert-ed`). Then the user cannot focus, click or
  hear any other element.
- **Live regions** (`aria-live`) and scripts stay as they are. Thus the user still hears an
  announcement outside, such as a toast's.
- **Calls stack**: an element stays hidden until you undo every call that hid it. An element
  that was hidden before keeps its own attribute.

`{ parent }` limits them to one part of the page.

## API

| Function                            | What it does                                       |
| ----------------------------------- | -------------------------------------------------- |
| `hideOthers(targets, { parent? })`  | `aria-hidden` on everything else; returns the undo |
| `inertOthers(targets, { parent? })` | `inert` on everything else; returns the undo       |

`targets` is an element or a list of them. They skip `null` and `undefined` in the list.
`parent` is where to start, `<body>` by default.

## Accessibility

Use `inertOthers` for modal content. Then everything behind it is out of reach for every user,
as with a modal `<dialog>`. `hideOthers` hides the rest only from assistive technology. Without
a focus trap, keyboard users can then reach what screen reader users cannot hear. It also leaves
focusable elements inside `aria-hidden`, and an audit flags that.

## Testing

Check the attributes with a harness: `await page.attributeOf('sidebar', 'inert').should.not.be.null()`. An inert element takes no
focus, so `focus()` on it leaves focus where it was.
