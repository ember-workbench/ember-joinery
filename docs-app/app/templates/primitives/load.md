# Load

`load()` makes a component that loads another, so you can split a bundle by hand. It shows its
`<:loading>` block while an `import()` (or any promise) is pending. It shows `<:error>` if the
load fails, and the loaded component when it is there. It is ember-primitives' `load`.

<Example @name="load-on-demand" @title="A component loaded when it renders" />

## Usage

```gts
import { load } from '@ember-joinery/primitives/load'

const Chart = load(() => import('./revenue-chart.gts'))

<template>
  <Chart>
    <:loading>Loading the chart…</:loading>
    <:error as |error|>The chart didn't load: {{error.reason}}</:error>
    <:success as |RevenueChart|><RevenueChart @year={{2026}} /></:success>
  </Chart>
</template>
```

It takes a component, a promise of one, or a function that returns either. An imported module
stands for its default export. It calls a function only the first time that the component
renders. It keeps the result, so later renders show it at once. Without a `<:success>` block,
the loaded component renders on its own, with no arguments. Type the loaded component's
signature with `load<Signature>(…)`.

## API

| Block        | Yields                 | When                                            |
| ------------ | ---------------------- | ----------------------------------------------- |
| `<:loading>` |                        | While the promise is pending                    |
| `<:error>`   | `{ reason, original }` | When the function threw or the promise rejected |
| `<:success>` | the loaded component   | Once it has loaded                              |

`reason` says which step failed (`"Passed function threw an exception"` or `"Promise rejected
while waiting to resolve"`). `original` is what was thrown.

### From ember-primitives

It is the same API. Joinery also unwraps the module of an `import()`. It treats a class
component as the value, not as a function to call. When there is no `<:success>` block, it
renders the component itself.

## Testing

`render()` and `settled()` wait for the promise, so the loaded component is there when they
resolve.
