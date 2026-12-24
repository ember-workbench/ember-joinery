# Service

State that a whole app shares, such as the toaster's queue or the color scheme. It needs no
registered Ember service. `service` makes one instance of a class for each owner, the first time
something asks for it. It destroys the instance with the owner. Each test has its own owner, so
each test starts fresh.

<Example @name="service-counter" @title="One cart for the whole app" />

A name in place of the class reads a service that is registered with the app, as `@service`
does. Thus a template needs no backing class to use one:

<Example @name="service-router" @title="A registered service, by name" />

## Usage

```gts
import { tracked } from '@glimmer/tracking'
import { service } from '@ember-joinery/primitives/service'

class Cart {
  @tracked count = 0
  add = () => (this.count += 1)
}

// In JavaScript: anything with an owner (a component, route or controller), and the class
class AddToCart extends Component {
  get cart() {
    return service(this, Cart)
  }
}

// In a template: the class alone
<template>{{#let (service Cart) as |cart|}}{{cart.count}}{{/let}}</template>
```

Joinery constructs the class with the owner, and sets that owner on it. Thus `@service`
injections work in it after its constructor. For cleanup, call `registerDestructor(this, …)` in
the constructor. You can give a function in place of the class. Joinery calls it once for each
owner to make the instance: `service(this, () => new Cart(42))`.

Unlike `@service`, it registers nothing by name. Thus a module that never asks for the class
never loads it. It is ember-primitives' `createService`, with a template form.

## A registered service

`(service "router")` in a template, and `service(this, 'router')` in JavaScript, return the
service registered under that name. Its type comes through `@ember/service`'s `Registry`. It
throws if there is none.

## Loading a service on demand

`asyncService` is for a service whose class pulls in something large. The loader runs the first
time that any part of the app asks. After that, everything that asks with the same loader shares
one instance for each owner.

<Example @name="service-async" @title="A service loaded when first asked for" />

```ts
import { asyncService } from '@ember-joinery/primitives/service'

const loadRates = () => import('./exchange-rates.ts') // default export: the class

class Price extends Component {
  get rates() {
    return asyncService(this, loadRates)
  }
}
```

It returns a reactive state, not the instance. The state is `isLoading` while the class loads,
then `resolved` (the instance) or `error` (`{ reason, original }`). The loader resolves with the
class, a function returning the instance, or a module whose default export is either. The loader
itself is the key, so share one function.

### From ember-primitives

| ember-primitives                         | Joinery                                                              |
| ---------------------------------------- | -------------------------------------------------------------------- |
| `createService(this, Class)`             | `service(this, Class)`, also `(service Class)` in a template         |
| `(service "router")` (`helpers/service`) | `(service "router")`, also `service(this, 'router')`                 |
| `createAsyncService(this, loader)`       | `asyncService(this, loader)`, with one instance per owner (per test) |

## Testing

A test can get the same instance through the test's owner, `service(this.owner, Cart)`. But
prefer to drive the components that use it, as a user would.
