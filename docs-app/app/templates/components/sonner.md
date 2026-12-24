# Sonner

A toast component for Ember.

<Example @name="sonner-demo" @title="Sonner" />

## About

[emilkowalski](https://twitter.com/emilkowalski) builds and maintains
[Sonner](https://sonner.emilkowal.ski). Joinery's Sonner is a port of sonner 2.0.7, the version that
upstream renders. It has the same `toast()`, `<Toaster>` arguments, markup and CSS, with shadcn's
look on top. It is Joinery's only toast. The [Toast](/components/toast.md) page says why.

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add toaster
```

It also copies the components that it uses: Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). It includes
sonner's CSS. Then add the Toaster, once, to your application template:

```gts
// app/templates/application.gts
import { Toaster } from '@ember-joinery/ember'

<template>
  <main>{{outlet}}</main>
  <Toaster />
</template>
```

## Usage

```gts
import { toast } from '@ember-joinery/ember'
```

```gts
toast('Event has been created.')
```

`toast()` works from anywhere: a component's action, a route, a plain function. In a template,
call it from a function of your own, as the examples do. Or bind its arguments with `fn`:

```gts
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, toast } from '@ember-joinery/ember'

<template>
  <Button {{on "click" (fn toast "Event has been created." undefined)}}>Show Toast</Button>
</template>
```

(The `undefined` keeps the click event out of `toast`'s options.)

Toasts belong to the app, not the page. `toast()` shows them in the app that renders a `<Toaster>`,
so each test has its own toasts (see [Testing](#testing)). `toastsFor(this)` names the app from
anything with an owner: `toastsFor(this).success('Saved')`.

A new toast reaches the Toaster a microtask after `toast()`, as sonner's reaches its Toaster a
tick later. So you can call `toast()` while the page renders, from a constructor or a getter. This
works even below a Toaster that has already rendered. `toast.getToasts()` has the new toast at once,
and `await settled()` waits for it to show.

The examples on this page show their toasts in the guide's one Toaster, top center, as
ui.shadcn.com's do. This Toaster takes the look of the preview that you last pressed or focused.
That look is the preview's style, base colour, radius, dark mode and direction. So the frame's
switchers apply to the toasts too.

A preview at a fixed width (375, 768 or 1440) is an `<iframe>`. The guide's Toaster is not in it.
The toasts of such a preview show at the page's width. They use the look of the last preview that
you used outside an iframe.

## Types

<Example @name="sonner-types" @title="Types" />

## Description

<Example @name="sonner-description" @title="Description" />

## Position

Use the `position` option to change the position of the toast.

<Example @name="sonner-position" @title="Position" />

The Toaster's `@position` sets where toasts go when they have no position of their own. The default
is `bottom-right`, as sonner's is. Each position in use gets a list of its own.

## API Reference

See the [Sonner API Reference](https://sonner.emilkowal.ski/getting-started) for more
information. Joinery's arguments are sonner's props, as `@` arguments. Where sonner takes a React
node (a title, an icon, a custom toast), Joinery takes text or a component.

### Toaster

| Argument              | Type                                | Default              | What it does                                                                                                                |
| --------------------- | ----------------------------------- | -------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `@position`           | `ToastPosition`                     | `bottom-right`       | Where toasts show, unless a toast says                                                                                      |
| `@theme`              | `'light'` \| `'dark'` \| `'system'` | the page's           | Dark while `<html>` has the `dark` class, as upstream's follows next-themes                                                 |
| `@richColors`         | `boolean`                           |                      | Colours toasts by type (success green, error red…)                                                                          |
| `@expand`             | `boolean`                           |                      | Shows the stack expanded, not only on hover                                                                                 |
| `@duration`           | `number` (ms)                       | `4000`               | How long toasts show                                                                                                        |
| `@visibleToasts`      | `number`                            | `3`                  | How many show at once                                                                                                       |
| `@gap`                | `number` (px)                       | `14`                 | The space between expanded toasts                                                                                           |
| `@closeButton`        | `boolean`                           |                      | Gives every toast a close button                                                                                            |
| `@invert`             | `boolean`                           |                      | Dark toasts on a light theme, light on a dark one                                                                           |
| `@offset`             | `string` \| `number` \| per side    | `24px`               | The space from the viewport's edges                                                                                         |
| `@mobileOffset`       | `string` \| `number` \| per side    | `16px`               | The same, on screens 600px wide or less                                                                                     |
| `@hotkey`             | `string[]`                          | `['altKey', 'KeyT']` | The keys that expand and focus the stack                                                                                    |
| `@dir`                | `'ltr'` \| `'rtl'` \| `'auto'`      | where the Toaster is | The lists' direction                                                                                                        |
| `@swipeDirections`    | `SwipeDirection[]`                  | its position's sides | Which ways a toast can be swiped off                                                                                        |
| `@icons`              | `ToastIcons`                        | lucide's             | A component per type (`success`, `info`, `warning`, `error`, `loading`), and `close`                                        |
| `@toastOptions`       | `ToastOptions`                      |                      | Options for every toast: `className`, `classNames`, `duration`, `style`, `unstyled`, `closeButton`, `closeButtonAriaLabel`… |
| `@style`              | `{ [property]: string }`            | upstream's tokens    | Styles for each list, such as sonner's `--normal-bg`                                                                        |
| `@containerAriaLabel` | `string`                            | `Notifications`      | The region's name, before the hotkey                                                                                        |
| `@id`                 | `string`                            |                      | Shows only the toasts made with this `toasterId`                                                                            |
| `@name`               | `string`                            |                      | Its name, for `ToasterHarness`                                                                                              |

`@icons`, `@style` and `@toastOptions.classNames` add to upstream's values (its lucide icons, its
`--normal-bg: var(--popover)` tokens, its `jn-toast` class). They do not replace them.
Attributes, such as `class`, go on each list, as sonner's `className` does.

### toast()

| Call                                                                          | What it shows                                                                                  |
| ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| `toast(message, options?)`                                                    | A toast. Returns its id                                                                        |
| `toast.success(message, options?)`                                            | A success toast; also `info`, `warning`, `error` and `message`                                 |
| `toast.loading(message, options?)`                                            | A loading toast, which stays until you update or dismiss it                                    |
| `toast.promise(promise, { loading, success, error, description?, finally? })` | Loading while it waits, then `success` (given the result) or `error`. Returns `{ id, unwrap }` |
| `toast.custom(Component, options?)`                                           | A toast drawn by your component, which gets `@id` and `@dismiss`                               |
| `toast.dismiss(id?)`                                                          | Closes the toast with that id (or `toast.promise()`'s result), or every toast                  |
| `toast.getHistory()`, `toast.getToasts()`                                     | Every toast made; those not dismissed                                                          |

To update a toast in place, call `toast()` again with its `id`. This is how a loading toast turns
into its outcome.

**`toast.promise()` returns `{ id, unwrap }`**, where sonner's returns the id with `unwrap` on
it. Use `.id` where you need the id (`toast.success('Done', { id: result.id })`).
`toast.dismiss()` takes either, so sonner's `const id = toast.promise(…); toast.dismiss(id)` still
closes the toast. If it gets anything else that is not an id, it closes nothing. Ember's debug build
then warns (`joinery.toast.dismiss-id`).

### Toast options

| Option                                                                 | Type                              | What it does                                                                 |
| ---------------------------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------- |
| `description`                                                          | `string` \| component             | A line under the title                                                       |
| `action`, `cancel`                                                     | `{ label, onClick }` \| component | A button. It closes the toast; an action's `event.preventDefault()` keeps it |
| `id`                                                                   | `string` \| `number`              | Its id, to update or dismiss it later                                        |
| `duration`                                                             | `number` (ms)                     | How long it shows; `Infinity` keeps it                                       |
| `position`                                                             | `ToastPosition`                   | Where it shows                                                               |
| `icon`                                                                 | component \| `null`               | Its icon, in place of its type's; `null` for none                            |
| `closeButton`                                                          | `boolean`                         | A close button, whatever the Toaster says                                    |
| `dismissible`                                                          | `boolean`                         | `false`: no swipe, no close button                                           |
| `richColors`, `invert`                                                 | `boolean`                         | As the Toaster's, for this toast                                             |
| `onDismiss`, `onAutoClose`                                             | `(toast) => void`                 | Called when it is closed, or when its time runs out                          |
| `className`, `classNames`, `descriptionClassName`, `style`, `unstyled` |                                   | Its styling, as sonner's                                                     |
| `toasterId`                                                            | `string`                          | The Toaster (`@id`) that shows it                                            |
| `testId`                                                               | `string`                          | Rendered as `data-testid`                                                    |

### Data attributes

The markup is sonner's, so sonner's CSS and its documented selectors work:

| Element              | Attributes                                                                                                                                                                                                                                   |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `<section>` (region) | `aria-live="polite"`, `aria-label`, `data-test-jn="toaster"`, `data-test-jn-name`                                                                                                                                                            |
| `<ol>` (each list)   | `class="toaster group"`, `data-sonner-toaster`, `data-sonner-theme`, `data-y-position`, `data-x-position`, `dir`, `data-test-jn-part="list"`, `data-test-jn-value` (its position)                                                            |
| `<li>` (each toast)  | `class="jn-toast"`, `data-sonner-toast`, `data-type`, `data-styled`, `data-mounted`, `data-front`, `data-visible`, `data-expanded`, `data-removed`, `data-swiping`, `data-rich-colors`… `data-test-jn="toast"`, `data-test-jn-name` (its id) |
| inside a toast       | `[data-icon]`, `[data-content]`, `[data-title]`, `[data-description]`, `[data-button][data-action]`, `[data-button][data-cancel]`, `[data-close-button]`, each with a `data-test-jn-part`                                                    |

Each list is in the browser's [top layer](/primitives/top-layer.md), so toasts show above
dialogs, sheets and popovers. When a toast arrives, its list moves above any layer opened since.
A press on a toast closes no [dismissable layer](/primitives/dismiss.md).

## Keyboard interactions

| Key         | What it does                                        |
| ----------- | --------------------------------------------------- |
| `Alt` + `T` | Expands the stack and moves focus to it (`@hotkey`) |
| `Tab`       | Moves between the toasts and their buttons          |
| `Escape`    | Collapses the stack, when focus is in it            |

When focus leaves the stack, it goes back to where it was before. Focus from the keyboard (`Tab`, or
the hotkey) expands the stack, as the pointer does. It also pauses the timers until focus leaves. So
a keyboard user has the same time as a pointer user. Sonner pauses only for the pointer.

A click or a tap on a toast also focuses it. This focus does not hold the stack open. When the
pointer leaves, the stack collapses and the timers run again, as in sonner.

## Accessibility

- The region is a `<section>` with `aria-live="polite"`, so screen readers announce each toast when
  it arrives. Its name is `Notifications alt+T`. With two Toasters on a page, give each its own
  `@containerAriaLabel`.
- The timers pause while the pointer or the keyboard's focus is on the stack. They also pause while
  the page is hidden. For a message that the user must act on, give it `duration: Infinity`, or use
  an Alert Dialog.
- An action needs a label that says what it does (`Undo`). A close button's name is `Close toast`,
  unless `@toastOptions.closeButtonAriaLabel` gives another name.
- With `@richColors`, sonner's success and info text are slightly under 4.5:1 against their
  backgrounds at the toasts' 13px. To meet WCAG AA, set darker `--success-text` and
  `--info-text` in your CSS on `[data-sonner-toaster]`.
- Animations stop with `prefers-reduced-motion`, in sonner's CSS.

## Testing

`ToasterHarness` from `@ember-joinery/test-support` drives a `<Toaster>`, and `ToastHarness` drives
one toast in it. Toasts belong to the app, so give each test its own toasts with
`setupToaster(hooks)`. Also render a `<Toaster>` beside what you test. Your app renders its Toaster
in the application template, but a rendering test does not render that template:

```gts
import { module, test } from 'qunit'
import { setupRenderingTest } from 'my-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { Toaster } from '@ember-joinery/ember'
import { ButtonHarness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'

module('saving', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('it says so', async function () {
    await render(<template><SaveButton /><Toaster /></template>)
    await new ButtonHarness('save').click()
    const toast = new ToasterHarness().toast()
    await toast.read('title').should.equal('Saved')
    await toast.clickAction() // Undo
  })
})
```

`setupToaster(hooks)` points `toast()` at each test's owner from the start of the test. So a toast
made before the Toaster renders still goes to that test, never to the next one.

| `ToasterHarness`                            | What it is                                                          |
| ------------------------------------------- | ------------------------------------------------------------------- |
| `toasts`, `titles`                          | Every toast (a `ToastHarness` each), and their titles, newest first |
| `toast(id or { index })`                    | One toast: the newest, or by its id or index                        |
| `count`                                     | How many it shows, not counting any on their way out                |
| `positions`, `lists`                        | The positions in use, and their `<ol>`s                             |
| `theme`, `label`                            | `light` or `dark`; the region's name                                |
| `isExpanded`                                | Whether the stack is expanded                                       |
| `hover(position?)`, `unhover()`             | Puts the pointer on a list, and takes it off                        |
| `pressHotkey(keys?)`                        | Presses Alt+T (or the given `@hotkey`)                              |
| `waitForToast(title?)`, `waitForNoToasts()` | Waits for a toast (one made later), or for all to go                |

| `ToastHarness`                                                                       | What it is               |
| ------------------------------------------------------------------------------------ | ------------------------ |
| `id`, `title`, `description`, `type`, `position`                                     | What it shows, and where |
| `isFront`, `isVisible`, `isExpanded`, `isMounted`, `isRemoved`                       | Its place in the stack   |
| `isLoading`, `isPromise`, `isDismissible`, `isStyled`, `hasRichColors`, `isInverted` | Its kind                 |
| `icon`, `action`, `cancel`, `closeButton`                                            | Its parts, or `null`     |
| `clickAction()`, `clickCancel()`, `close()`                                          | Presses its buttons      |
| `swipe(direction, { distance, duration })`                                           | Swipes it with a pointer |
| `focus()`                                                                            | Focuses it               |

An exit takes 200ms, and the tests wait for it. When `close()` or `clickAction()` resolves, the
toast is gone. A toast's own timer does not delay tests. To test the timer, give the Toaster a short
`@duration`, and use `waitForNoToasts()`.

## Upstream

shadcn/ui's [Sonner](https://ui.shadcn.com/docs/components/radix/sonner), from
`apps/v4/registry/bases/radix/ui/sonner.tsx` at shadcn-ui/ui@8ab2771, in the Nova style, on
[sonner](https://github.com/emilkowalski/sonner) 2.0.7 (its `toast`, `Toaster` and
`styles.css`). The headless part is [Toast](/primitives/toast.md) in the primitives.
