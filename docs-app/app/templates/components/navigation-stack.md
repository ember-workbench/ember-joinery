# Navigation Stack

Push and pop navigation for a phone: a link pushes a screen, and the back button pops it.

shadcn/ui has no navigation stack: this is Joinery's own, with SwiftUI's `NavigationStack` as
its model. The Ember router drives it. The nested routes are the stack, so a deep link and the
browser's back button work. It is a part for application shells, together with
[Navigation Bar](/components/navigation-bar.md).

<Example @name="navigation-stack-demo" @title="Navigation Stack" />

## Installation

```bash
pnpm add @ember-joinery/ember lucide
```

Or copy the source into your app, so that you can change it
([Copy components](/getting-started/copy.md)):

```bash
npx ember-joinery add navigation-stack
```

It also copies the components that it uses: Button and Icon.

Import Joinery's CSS once (see [Installation](/getting-started/installation.md)). Then import
the component where you use it:

```gts
import { NavigationStack } from '@ember-joinery/ember'
```

## Usage

```gts
<NavigationStack @root="contacts" as |stack|>
  <stack.BackButton />
  {{outlet}}
</NavigationStack>
```

`@root` names the route that is the first screen. The depth is the number of route segments that the
current route is below it. A last `index` does not count. `stack.back` goes to the parent route of
the current route. It does not use the browser's history. So a screen that the user opened from a
link still has a back.

## Routes

The guide cannot register routes for an example, so this section shows the code and no live
example. The example at the top of the page uses `@depth` and `@onBack` in place of routes.

Nest each screen's route in the route of the screen before it:

```ts
// app/router.ts
Router.map(function () {
  this.route('contacts', function () {
    this.route('contact', { path: '/:id' }, function () {
      this.route('edit')
    })
  })
})
```

| Route                    | URL                | Depth |
| ------------------------ | ------------------ | ----- |
| `contacts.index`         | `/contacts`        | 0     |
| `contacts.contact.index` | `/contacts/7`      | 1     |
| `contacts.contact.edit`  | `/contacts/7/edit` | 2     |

Render the stack in the template of the root route, around its `{{outlet}}`. Render each
screen in the template of a leaf route (`contacts/index`, `contacts/contact/index`), so one
screen shows at a time:

```gts
// app/templates/contacts.gts
<template>
  <NavigationStack @root="contacts" as |stack|>
    <NavigationBar as |bar|>
      <bar.Leading><stack.BackButton /></bar.Leading>
      <bar.Title>Contacts</bar.Title>
    </NavigationBar>
    {{outlet}}
  </NavigationStack>
</template>
```

A `<LinkTo @route="contacts.contact" @model={{contact.id}}>` pushes a screen. The back button
at `/contacts/7/edit` goes to `/contacts/7`: the router keeps the dynamic segments of the
parent route.

## Without routes

`@depth` sets the depth and replaces the router's. Use it with `@onBack` for a stack that has
no routes, such as a stack in a sheet. The example at the top of the page is one.

## View transitions

Where the browser has View Transitions, a change of depth between two routes slides the screens.
This does not happen for a user who asked for reduced motion. A push brings the new screen from the
inline end. A pop sends the old screen back there. Right to left, the directions mirror. In a
browser without View Transitions, the screens change with no animation.

The browser must draw the old screen before the router changes it. Thus the stack aborts the
transition and tries it again inside the view transition. These limits follow:

- The promise of the first `transitionTo()` rejects with `TransitionAborted`. Do not `await` it
  for a push or a pop, or catch that error.
- The new try is a new transition. The `data` that you put on the first transition is lost.
- A slow `model` hook holds the old screen until it resolves. The router shows no loading
  substate during that time, because the view transition waits for the new screen.
- A `routeWillChange` listener sees the transition two times.

`@animated={{false}}` avoids all of these limits: the stack leaves the transition alone.

In a test the stack starts no view transition, because `settled()` cannot wait for the browser
to start it. The screens change as in a browser without View Transitions.

The root has `data-transitioning` only while the stack's own view transition runs. The view
transition name and the slide need that attribute. Thus, on a page with more than one stack, only
the stack whose route changes animates. A view transition that the app starts (for a theme change,
for example) does not slide a stack. A stack with `@depth` does not start a view transition and
never has the attribute.

## Edge swipe

A swipe with a touch or a pen makes the stack go back. It must start within 20px of the stack's
inline-start edge, and move more than 80px toward the inline end. `@edgeSwipe` sets when:

- `auto` (the default): only in an installed app, that is a standalone PWA, or an Electron or
  Tauri window. In a browser tab the browser's own back gesture stays in control.
- `true`: always.
- `false`: never.

While the swipe is active, the stack has `touch-action: pan-y pinch-zoom`, so the browser sends
it the horizontal moves.

## RTL

Right to left (see [Direction](/primitives/direction.md)), the back button's chevron points right.
The edge for the swipe is the right edge. The screens slide the other way.

## API Reference

| Argument     | Type                | Default               | What it does                                                 |
| ------------ | ------------------- | --------------------- | ------------------------------------------------------------ |
| `@root`      | `string`            | the application route | The route that is the first screen                           |
| `@depth`     | `number`            | from the router       | The depth, controlled                                        |
| `@onBack`    | `() => void`        |                       | Called to go back, in place of the transition to the parent  |
| `@animated`  | `boolean`           | `true`                | Whether a change of depth runs in a view transition          |
| `@edgeSwipe` | `"auto" \| boolean` | `auto`                | When a swipe from the inline-start edge goes back            |
| `@name`      | `string`            |                       | Its name, for `NavigationStackHarness` (`data-test-jn-name`) |

It yields one object:

| Member       | Type              | What it is                                                |
| ------------ | ----------------- | --------------------------------------------------------- |
| `depth`      | `number`          | How many screens are below the current screen             |
| `canGoBack`  | `boolean`         | Whether `depth` is more than 0                            |
| `back`       | `() => void`      | Goes back: `@onBack`, or a transition to the parent route |
| `direction`  | `"push" \| "pop"` | Which way the last change of depth went                   |
| `BackButton` | component         | A ghost [Button](/components/button.md) that calls `back` |

`BackButton` takes `@label` (default `Back`) and `@always` (default `false`: it renders only
when `canGoBack`), and attributes on its `<button>`.

### Data attributes

| Part        | Attribute                          | Value                               |
| ----------- | ---------------------------------- | ----------------------------------- |
| root        | `data-jn-navigation-stack`         | present                             |
| root        | `data-depth`                       | the depth                           |
| root        | `data-direction`                   | `push` or `pop`                     |
| root        | `data-edge-swipe`                  | present while the swipe is active   |
| root        | `data-animated`                    | `false` with `@animated={{false}}`  |
| root        | `data-transitioning`               | present during its view transition  |
| root        | `data-test-jn`                     | `navigation-stack`                  |
| root        | `data-test-jn-wrapper`             | present: it wraps the app's screens |
| content     | `data-jn-navigation-stack-content` | present                             |
| back button | `data-jn-navigation-stack-back`    | present                             |

### CSS variables

The stack has none. During its view transition, its name is `jn-navigation-stack`. To change the
animation, style `::view-transition-old(jn-navigation-stack)` and
`::view-transition-new(jn-navigation-stack)`.

## Keyboard interactions

| Key              | What it does                                     |
| ---------------- | ------------------------------------------------ |
| `Tab`            | Moves focus to the back button, as to any button |
| `Enter`, `Space` | On the back button, goes back                    |

The browser's own back key or gesture works too, because the router owns the state.

## Accessibility

- The back button is a native `<button>` with its label as text. Its chevron is hidden from
  assistive technology.
- The edge swipe is a second way to go back. The back button is always the first way. Render it on
  each screen that has a back.
- The view transition does not run for a user who asked for reduced motion.
- The stack does not move focus when the screen changes. Move focus in the app, as for any
  route change.

## Testing

`NavigationStackHarness` from `@ember-joinery/test-support` drives a stack:

```ts
import { NavigationStackHarness } from '@ember-joinery/test-support'

const stack = new NavigationStackHarness('contacts') // <NavigationStack @name="contacts">
await stack.read('depth').should.equal(1)
await stack.back()
await stack.read('direction').should.equal('pop')
```

| Member              | What it is                                                           |
| ------------------- | -------------------------------------------------------------------- |
| `depth`             | How many screens are below the current screen                        |
| `canGoBack`         | Whether there is a screen to go back to                              |
| `direction`         | `push` or `pop`                                                      |
| `backButton`        | Its own back button, or `null`: not one of a stack inside it         |
| `backLabel`         | The back button's text, or `''`                                      |
| `back()`            | Clicks the back button                                               |
| `swipeBack()`       | Swipes with a touch from the inline-start edge toward the inline end |
| `isEdgeSwipeActive` | Whether the edge swipe goes back                                     |
| `content`           | The element that holds the screens                                   |
