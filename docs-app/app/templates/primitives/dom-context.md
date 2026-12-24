# DOM Context

Data that a provider shares with everything rendered inside it, as React's context does.
`<Provide>` makes the data. `<Consume>` reads the data of the nearest provider, which it finds
up the DOM. The read is synchronous and reactive. They are ember-primitives' `Provide` and
`Consume`.

<Example @name="dom-context-greeting" @title="A provider and a consumer" />

## Usage

```gts
import { tracked } from '@glimmer/tracking'
import { Consume, Provide } from '@ember-joinery/primitives/dom-context'

class Theme {
  @tracked accent = 'violet'
}

<template>
  <Provide @data={{Theme}}>
    <Consume @key={{Theme}} as |theme|>
      <p>The accent is {{theme.data.accent}}.</p>
    </Consume>
  </Provide>
</template>
```

The provider makes a class or function in `@data` into one instance, as
[`createStore`](/primitives/store.md) does. The instance has the provider's owner and lifetime.
It gives anything else as it is. The consumer's `@key` is the provider's `@data`, or its `@key`.
A class key gives the data its type. Providers with the same key are independent: a consumer
reads the nearest one above it.

## Examples

### Reactive data

The read is reactive. Every consumer under one provider reads the same instance:

<Example @name="dom-context-counter" @title="One counter, two consumers" />

### Independent providers

Providers with the same `@key` stay apart: each consumer reads the nearest one above it. A
string key also works, but then the consumer's data has no type:

<Example @name="dom-context-independent" @title="Two stores under one key" />

### A function as data

The provider calls a function in `@data` once, and the data is what it returns. Its destructors
run when the provider goes, so a timer or a subscription stops with it:

<Example @name="dom-context-timer" @title="A timer, read twice" />

## API

`Provide`:

| Argument   | Type                       | Default | What it does                                          |
| ---------- | -------------------------- | ------- | ----------------------------------------------------- |
| `@data`    | a value, class or function |         | What the subtree gets                                 |
| `@key`     | `string \| object`         | `@data` | What consumers ask for                                |
| `@element` | tag name \| `false`        | `div`   | The provider's element (`display: contents`), or none |

With `@element={{false}}`, the provider marks its place with an empty text node, so it adds no
element. Then siblings that come after it can find it too, not only its descendants.

`Consume` takes `@key` and yields `{ data }`. If there is no provider above, a read of `data`
throws.

`provided(node, key)` reads the same data from code: the nearest provider above `node`, or
`undefined` when there is none. Use it in a component that renders `node` itself, such as a
marker text node, and that must work with no provider too. Read it after `node` is in the DOM.
The [shell toolbar](/components/app-shell.md#toolbar) uses it.
