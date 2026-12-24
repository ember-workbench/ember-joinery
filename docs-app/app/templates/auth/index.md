# Auth

`@ember-joinery/auth` signs users in to an Ember app. It has one adapter contract, an adapter for
each common provider, a session, a route guard and the sign-in screens. The screens use only
Joinery components. The package ships no CSS.

<Example @name="auth-sign-in-form" @title="Sign In Form" />

The password in this example is `secret`. Type another password to see the error.

## Installation

```bash
pnpm add @ember-joinery/auth @ember-joinery/ember
```

Add the SDK of your provider, for example `@auth0/auth0-spa-js`. The package does not depend on
an SDK. Each adapter takes the SDK client that you make.

## Usage

Configure the session one time, in the application route. Then guard each route that needs a
user.

```ts
// app/routes/application.ts
import Route from '@ember/routing/route'
import { createAuth0Client } from '@auth0/auth0-spa-js'
import { auth0Adapter, session } from '@ember-joinery/auth'

export default class ApplicationRoute extends Route {
  async beforeModel() {
    const client = await createAuth0Client({
      domain: 'example.eu.auth0.com',
      clientId: 'YOUR_CLIENT_ID',
      authorizationParams: { redirect_uri: `${location.origin}/auth/callback` },
    })
    session(this).configure(auth0Adapter(client))
  }
}
```

```ts
// app/routes/studio.ts
import Route from '@ember/routing/route'
import type Transition from '@ember/routing/transition'
import { requireSignIn } from '@ember-joinery/auth'

export default class StudioRoute extends Route {
  beforeModel(transition: Transition) {
    return requireSignIn(this, transition)
  }
}
```

`session(this)` gives one session for each app. It needs no registration. Its `state` is
`unknown`, `signed-out` or `signed-in` with a `user`.

## The pages

- [Adapters](/auth/adapters.md): the contract, and an adapter for each provider.
- [Cookie sessions](/auth/cookie-sessions.md): a session in an `HttpOnly` cookie, with a
  password and passkeys.
- [Components](/auth/components.md): the sign-in form, the user menu, the passkey list and the
  callback page.
- [Testing](/auth/testing.md): the harnesses and the test adapter.

## Server rendering

On the server, the state stays `unknown`, and the session does not call the adapter. The guard
does nothing. The `UserMenu` shows a skeleton, not a Sign in button. The browser then checks the
state and shows the user.

## Accessibility

- The form uses `autocomplete="username webauthn"` and `current-password`, so a password
  manager can fill it.
- An error is an `Alert` with `role="alert"`. The passkey prompt has a `role="status"` line.
- The user menu is a menu button. It follows the WAI-ARIA menu button pattern.
