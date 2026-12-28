# @ember-joinery/auth

Sign-in for Ember apps, an opt-in add-on to [Joinery](https://ember-workbench.dev/joinery/). It
has one adapter contract, an adapter for each common provider, a session, a route guard and the
sign-in screens.

```bash
npm install @ember-joinery/auth @ember-joinery/ember @switchyard-ts/core @switchyard-ts/ember @real-enums/core
```

The package does not depend on a provider SDK. Add the SDK that you use, and give its client to
the adapter. The package ships no CSS: `@ember-joinery/ember`'s `joinery.css` styles its screens.

```ts
// app/routes/application.ts
import { auth0Adapter, session } from '@ember-joinery/auth'

session(this).configure(auth0Adapter(client))

// app/routes/studio.ts
import { requireSignIn } from '@ember-joinery/auth'

beforeModel(transition) {
  return requireSignIn(this, transition)
}
```

- **Adapters**: `auth0Adapter`, `oidcAdapter`, `clerkAdapter`, `supabaseAdapter`,
  `firebaseAdapter`, `workosAdapter`, `simpleAuthAdapter`, and `cookieAdapter` for a session in
  an `HttpOnly` cookie, with passkeys.
- **Session**: `session(this)` has the state (`unknown`, `signed-out` or `signed-in`) and the
  user. A sign-out in one tab signs out the other tabs. On the server, the state stays
  `unknown`.
- **Requests**: `authFetch(adapter)` sends the session with each request, and renews it on a 401.
- **Screens**: `SignInForm`, `SignInButton`, `UserMenu`, `PasskeyList` and `AuthCallback`.
- **Tests**: `memoryAdapter` keeps a session in memory. `@ember-joinery/auth/test-support` has a
  harness for each screen.

The guide: <https://ember-workbench.dev/joinery/guide/auth/index.md>.

## License

MIT. See `LICENSE.md` and `NOTICE`.
