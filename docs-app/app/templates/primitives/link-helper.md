# Link Helper

`(link href)` tells an app what it needs to know to render a link. It tells if the link leaves
the app (`isExternal`). It tells if the link is the current route (`isActive`, for an active
style or `aria-current`). It gives a click handler that routes it (`handleClick`). A design
system's own `Link` builds on it. It is ember-primitives' `link` helper.

<Example @name="link-helper-nav" @title="A nav that knows where you are" />

## Usage

```gts
import { on } from '@ember/modifier'
import { link } from '@ember-joinery/primitives/link-helper'

<template>
  {{#let (link "/settings" activeOnSubPaths=true) as |l|}}
    <a
      href="/settings"
      aria-current={{if l.isActive "page"}}
      target={{if l.isExternal "_blank"}}
      {{on "click" l.handleClick}}
    >Settings</a>
  {{/let}}
</template>
```

The `href` is the full path, with the app's `rootURL` (the router service has it as `rootURL`).
`isActive` is reactive. It is never true for an external link or for a link outside the
`rootURL`. `handleClick` turns a click on a link to one of the app's routes into a transition.
It leaves the rest to the browser, as [`properLinks`](/primitives/proper-links.md) does for
every link. With `properLinks` on the router, you do not need it.

## API

| Named argument             | Type                  | Default | What it does                                                        |
| -------------------------- | --------------------- | ------- | ------------------------------------------------------------------- |
| `includeActiveQueryParams` | `boolean \| string[]` | `false` | Whether query params count towards `isActive`: all, or these        |
| `activeOnSubPaths`         | `boolean`             | `false` | Whether the routes below count too (`/forum/1` on `/forum/1/posts`) |

| Yielded       | What it is                                               |
| ------------- | -------------------------------------------------------- |
| `isExternal`  | Whether the link goes to another origin                  |
| `isActive`    | Whether the link is the current route                    |
| `handleClick` | A click handler that routes a click on a link to the app |

The module also exports, for use in JavaScript:

| Export                                                | What it does                                       |
| ----------------------------------------------------- | -------------------------------------------------- |
| `isExternalLink(href)`                                | Whether `href` goes to another origin              |
| `isActiveLink(router, href, queryParams?, subPaths?)` | Whether `href` is the current route, as `isActive` |
| `dynamicSegments(routeInfo)`                          | A route's dynamic segment values, outermost first  |

### From ember-primitives

It is the same helper, from `@ember-joinery/primitives/link-helper` (ember-primitives'
`helpers/link`). Joinery's `isActive` also handles the app's `rootURL` when query params count.
With `includeActiveQueryParams=true`, the link's own params must match too, not only the current
URL's. The module's other exports have new names. Thus their names tell what they are about,
next to everything else that `@ember-joinery/primitives` exports:

| ember-primitives (`helpers/link`) | Joinery           |
| --------------------------------- | ----------------- |
| `isExternal(href)`                | `isExternalLink`  |
| `isActive(router, href, …)`       | `isActiveLink`    |
| `getParams(routeInfo)`            | `dynamicSegments` |
| `link` (also the default export)  | `link`            |

## Testing

`setupRouting` from `@ember-joinery/test-support` gives a test its own routes (see [Proper
Links](/primitives/proper-links.md#testing)). Then `visit()` and click as a user does.
