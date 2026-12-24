# Adapters

An adapter connects the session to one provider. Each adapter has the same contract,
`AuthAdapter`. Thus, you can change the provider and keep the routes and the screens.

<Example @name="auth-sign-in-redirect" @title="A Redirect Provider" />

The demo adapter stays on this page. A real redirect adapter goes to the provider.

## The contract

```ts
interface AuthAdapter {
  readonly transport: 'bearer' | 'cookie'
  readonly provider: string
  state(): Promise<SessionState>
  token(): Promise<string | null>
  subscribe(listener: () => void): () => void
  signIn(options?: { returnTo?: string }): Promise<void>
  signOut(): Promise<void>
  renew?(): Promise<boolean>
  handleCallback?(url: URL): Promise<{ returnTo: string }>
}
```

- A `bearer` adapter gives a token. Send it in the `Authorization` header.
- A `cookie` adapter keeps the session in an `HttpOnly` cookie. Its `token()` is always `null`.
- An error is an `AuthError`. Its `code` is `invalid`, `rate-limited`, `cancelled`, `provider`
  or `network`.

## The adapters

| Adapter                                      | Provider                           | Transport |
| -------------------------------------------- | ---------------------------------- | --------- |
| `auth0Adapter(client)`                       | Auth0 (`@auth0/auth0-spa-js`)      | bearer    |
| `oidcAdapter(manager, { provider })`         | Any OIDC server (`oidc-client-ts`) | bearer    |
| `clerkAdapter(clerk)`                        | Clerk (`@clerk/clerk-js`)          | bearer    |
| `supabaseAdapter(client, { signInPage })`    | Supabase Auth                      | bearer    |
| `firebaseAdapter(auth, { signInPage })`      | Firebase Auth                      | bearer    |
| `workosAdapter(client)`                      | WorkOS AuthKit                     | bearer    |
| `simpleAuthAdapter(session, { signInPage })` | ember-simple-auth                  | bearer    |
| `cookieAdapter(options)`                     | Your own server                    | cookie    |

`supabaseAdapter`, `firebaseAdapter` and `simpleAuthAdapter` use a sign-in page of your app. Its
default path is `/login`.

## The callback route

A redirect provider sends the user back to your app. Add a route for this, and render
`AuthCallback` in it. The provider must allow this URL.

```ts
// app/router.ts
this.route('auth-callback', { path: '/auth/callback' })
```

```gts
// app/templates/auth-callback.gts
import { AuthCallback } from '@ember-joinery/auth'

<template><AuthCallback /></template>
```

If the provider sends an error, the page shows the text of the provider as plain text, with Try
again. An old or used link gets its own message. Pick what the provider sends back:

<Example @name="auth-callback" @title="Auth Callback" />

## Requests to your API

`authFetch(adapter)` gives a `fetch` that sends the session. A bearer adapter adds the token. A
cookie adapter sends the cookie and the header `X-Requested-With: joinery-auth`. On a 401, it
renews the session one time and sends the request again. After a second 401, it starts the
sign-in with the current path as the return path.

Only the origin of the app gets the session. Give each other origin of your API in `origins`.
A request to any other origin goes out as it is, with no token.

```ts
import { authFetch, session } from '@ember-joinery/auth'

const fetch = authFetch(session(this).adapter!, { origins: ['https://api.example.com'] })
const response = await fetch('/api/posts')
```

## The return path

The session sends only a local path, such as `/studio/posts`, as the return path. It changes any
other value, such as `//evil.example`, to `/`. Thus, a link cannot send the user to another site
after the sign-in.
