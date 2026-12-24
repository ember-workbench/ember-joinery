# Focus

This module finds focusable elements, moves focus, and keeps focus from falling to `<body>`. In
ember-primitives, [tabster](https://tabster.io/) does this. Joinery does it without tabster.
There is nothing to set up. Joinery's components have their keyboard support as soon as they
render.

<Example @name="focus-restore" @title="Focus that stays in the list" />

## Coming from ember-primitives

Before its keyboard support works, ember-primitives asks an app to call `setupTabster(this)` in
its application route. It asks tests to call `setupTabster(hooks)`. Joinery needs neither. This
table shows what tabster does there, and where it is here:

| tabster (ember-primitives)                       | Joinery                                                            |
| ------------------------------------------------ | ------------------------------------------------------------------ |
| `setupTabster(this)`, `data-tabster` root        | Nothing to set up                                                  |
| Mover: arrow keys, `cyclic`, `memorizeCurrent`   | [Roving Focus](/primitives/roving-focus.md): `@loop`, the tab stop |
| `focusable: { isDefault }` (the selected tab)    | A roving item's `@active`; `restoreFocus`'s `preferred`            |
| Deloser: focus restored when its element goes    | `restoreFocus`, below                                              |
| Modalizer, focus trapping                        | [Focus Scope](/primitives/focus-scope.md): `@trapped`              |
| `focusable.findFirst`, `findLast`, `findNext`, … | `focusable`, below                                                 |
| `setupTabster(hooks)` in tests                   | Nothing; `tab()` from `@ember-joinery/test-support` for Tab        |

## Finding focusable elements

```ts
import { focusable } from '@ember-joinery/primitives/focus'

focusable.findAll({ container }) // what Tab reaches, in document order
focusable.findFirst({ container })
focusable.findLast({ container })
focusable.findNext({ container, currentElement }) // the next one after an element
focusable.findPrev({ container, currentElement })
focusable.findAll({ container, includeProgrammaticallyFocusable: true }) // tabindex="-1" too
focusable.isFocusable(element)
```

An element counts when it is enabled, shown and not `inert`. A disabled `<fieldset>` disables
what is in it. Shown means not `hidden`, not `display: none`, not `visibility: hidden`, and not
in a closed `<details>`. Also, Tab must reach it, or, with `includeProgrammaticallyFocusable`,
it must have a `tabindex` of its own.

A link needs an `href`. Positive tabindexes do not change the order of the results, as in Radix
and tabster. `accept` filters them further: `{ container, accept: el => … }`.

## Moving focus

```ts
import { focusElement, focusFirst } from '@ember-joinery/primitives/focus'

focusElement(input, { select: true }) // focus, and select an input's text
focusFirst([active, current, ...items]) // the first that takes focus
```

`focusFirst` tries each candidate until focus moves. As Radix's does, it stops at the candidate
that already has focus. Thus "the items after this one" never moves focus past where it started.
Both take `preventScroll`.

## Keeping focus when its element goes

`{{restoreFocus}}` keeps focus from falling to `<body>` when the focused element inside goes
away, as tabster's Deloser does. In the example above, complete the focused task. Focus moves to
another task, not to the top of the page.

```gts
import { restoreFocus } from '@ember-joinery/primitives/focus'

<template>
  <ul {{restoreFocus}}>
    {{#each this.tasks as |task|}}
      <li><button type="button" {{on "click" (fn this.done task)}}>Done</button></li>
    {{/each}}
  </ul>
</template>
```

Focus moves to, in order:

1. `preferred`, if it is inside and can take focus (`{{restoreFocus preferred=this.selectedTab}}`);
2. the element focused most recently inside that is still there;
3. the first focusable element inside, or the element itself if it takes focus;
4. and, if the element itself goes away with focus inside, the last focused element outside it.
   An example is the trigger that opened a menu.

It acts only when the focused element went away. If the user moves focus elsewhere, focus stays
there, even on `<body>` after a click on the page. `onRestore=(fn …)` gets the element that
focus is about to go to. If it returns `false`, it leaves focus to you.

## API

| Modifier argument | Type                                     | What it does                           |
| ----------------- | ---------------------------------------- | -------------------------------------- |
| `preferred`       | `HTMLElement \| null`                    | The element to move focus to first     |
| `onRestore`       | `(next: HTMLElement) => boolean \| void` | Called first; `false` cancels the move |

## Testing

A test cannot press the real Tab key, so `@ember-joinery/test-support` simulates it. It also
sends other keys to the element that has focus:

```ts
import { pressKey, tab, tabOrder, typeKeys } from '@ember-joinery/test-support'

await tab() // keydown on the focused element; unless prevented, focus moves on
await tab({ shift: true })
tabOrder(form) // the elements Tab visits, in a browser's order
await pressKey('ArrowDown') // keydown and keyup on the focused element; true if prevented
await typeKeys('ba') // a key press per character, for typeahead
```

`tab()` follows a browser's rules. Positive tabindexes come first, then document order, with one
stop for each group of native radio buttons. Past the last element, focus leaves the page, and
then nothing has focus. It leaves out the test runner's own controls. `pressKey` and `typeKeys`
send key events only, so they do not type into inputs or press buttons. For those, use `typeIn`
and `click`.
