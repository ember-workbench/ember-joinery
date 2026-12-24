# Link

A light wrapper around the [anchor
element](https://developer.mozilla.org/en-US/docs/Web/HTML/Element/a). If the `@href` that you
pass is not on the same domain, it makes your link an external link. It is ember-primitives'
`Link`.

Most of the time, especially for in-app navigation, use the native `<a>` element. For consistent
usage and behavior in a design system, lint against `<a>`. Use the design system's own version
of `<Link />`, which wraps _this_ `<Link />`.

The `<Link />` component gives more behavior and utilities for styles and for context. An
example is a `<nav>`, or another UI pattern that stays across page navigations.

`<Link />` automatically makes an `href` on a different domain external. It adds
`target='_blank'` and `rel='noreferrer noopener'`.

<Example @name="link-demo" @title="An internal and an external link" />

## Features

- Full keyboard navigation
- Active state
- "Just an `<a>`"

## Usage

```gts
import { Link } from '@ember-joinery/primitives/link'

<template>
  <Link @href="..." as |a|>
    {{if a.isActive "active!"}}
    {{if a.isExternal "external!"}}
  </Link>
</template>
```

A click on a link to one of the app's routes is a transition. Thus `<Link>` works without
[`properLinks`](/primitives/proper-links.md), and with it, nothing changes. The `@href` is the
full path, with the app's `rootURL`. The active state comes from the [link
helper](/primitives/link-helper.md). You can use that helper to write a link of your own.

## API

| Argument                    | Type               | What it does                                                        |
| --------------------------- | ------------------ | ------------------------------------------------------------------- |
| `@href`                     | `string`           | Where it goes: a path with the `rootURL`, or a URL                  |
| `@includeActiveQueryParams` | `true \| string[]` | Whether query params count towards the active state: all, or these  |
| `@activeOnSubPaths`         | `true`             | Whether it is active on the routes below its own (`/forum/1/posts`) |
| `@name`                     | `string`           | Its name, for its harness                                           |

With `@includeActiveQueryParams={{true}}`, the link is active only where every query param
matches its own. With a list, only those params count. With `@activeOnSubPaths`, `/forum/1` is
active on `/forum/1`, `/forum/1/posts` and anything else below it. Without it, the link is
active on `/forum/1` alone.

| Yielded      | What it is                                                                         |
| ------------ | ---------------------------------------------------------------------------------- |
| `isExternal` | Whether `@href` is on another site, for telling the user they are about to leave   |
| `isActive`   | Whether `@href` is the current page (see the arguments). Never for an external one |

### State Attributes

| Attribute      | When                                                                                          |
| -------------- | --------------------------------------------------------------------------------------------- |
| `data-active`  | `"true"` when `@href` is the current URL; absent otherwise                                    |
| `aria-current` | `page` when it is active; with `@activeOnSubPaths`, `true` (on its own route and those below) |

<Example @name="link-active" @title="Styling the active link" />

### From ember-primitives

It is the same component, on Joinery's [link helper](/primitives/link-helper.md). Thus an
`@href` with the app's `rootURL` is active when query params count too. With
`@includeActiveQueryParams={{true}}`, its own params must match as well (see the helper's
notes).

## Accessibility

The current page's link has `aria-current="page"`, which screen readers announce. A link with
`@activeOnSubPaths` marks a section, not one page. Thus, wherever it is active, it has
`aria-current="true"`, as ember-primitives' does. This is true on its own route and on the
routes below it. An external link opens a new tab. Say so, with text or an icon that has a
label: `isExternal` tells you when.

## Testing

`LinkHarness` drives a `<Link>`, internal or external. In a test, `setupRouting` gives the app
its routes (see [Proper Links](/primitives/proper-links.md#testing)).

```ts
import { LinkHarness } from '@ember-joinery/test-support'

const forum = new LinkHarness('forum') // <Link @name="forum">
forum.href
forum.text
forum.isCurrent // from aria-current; current is its value: 'page', 'true' or null
forum.opensInNewTab // an external one does
forum.isIsolated // rel has noopener and noreferrer
await forum.follow()
```
