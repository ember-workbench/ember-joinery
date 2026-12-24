# Query Params

Read and write the URL's query params from a template, with no controller or router injection.
`{{qp "view"}}` is the current value. `{{withQP "view" "grid"}}` is an `href` that sets it.
`castToBoolean` reads a flag. They are ember-primitives' `qp` utilities.

<Example @name="query-params-view" @title="A view kept in the URL" />

## Usage

```gts
import { castToBoolean, qp, withQP } from '@ember-joinery/primitives/qp'

<template>
  <a href={{withQP "view" "grid"}}>Grid</a>
  <a href={{withQP "view" null}}>Default</a>

  {{#if (castToBoolean (qp "compact"))}}…{{/if}}
</template>
```

`qp` reads the current route's query params from the router service, and updates when the URL
does. `withQP` returns the current URL (with the app's `rootURL`) with the param set, or removed
for `null`. For a transition instead of a page load, the app's router needs
[`properLinks`](/primitives/proper-links.md). Or else the link needs a click handler (see the
[link helper](/primitives/link-helper.md)).

As with any Ember query param, a transition keeps a query param only where a controller declares
it (`queryParams = ['view']`). `qp` reads one from a URL that you visit in both cases.

## API

| Export                 | What it returns                                                                                 |
| ---------------------- | ----------------------------------------------------------------------------------------------- |
| `(qp name)`            | The param as a string, or `undefined` when the URL does not have it                             |
| `(withQP name value)`  | An `href`: the current URL with `name` set to `value` (`null` removes)                          |
| `castToBoolean(value)` | `false` for no value and `''`, `0`, `false`, `f`, `off`, `no`, `null`, `undefined`; else `true` |

### From ember-primitives

The names are the same. `withQP` keeps the app's `rootURL` and can remove a param.
`castToBoolean` matches its words in any case (`FALSE` too).

## Testing

In an application test, `visit('/products?view=grid')` and read the page. To give a test its
own routes, use `setupRouting` from `@ember-joinery/test-support` (see
[Proper Links](/primitives/proper-links.md#testing)).
