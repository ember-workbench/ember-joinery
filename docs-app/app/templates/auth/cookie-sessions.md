# Cookie sessions

`cookieAdapter` is for a session that your server keeps in an `HttpOnly` cookie. Use it with
Rails, Django, Auth.js, Better Auth, or a sign-in of your own. JavaScript never sees a token.

```ts
import { cookieAdapter, session } from '@ember-joinery/auth'

session(this).configure(
  cookieAdapter({
    me: '/studio/me',
    signIn: '/studio/login',
    signOut: '/studio/logout',
    passkeys: {
      base: '/studio/passkeys',
      webauthn: () => import('@simplewebauthn/browser'),
    },
  }),
  { signInRoute: 'login' },
)
```

The passkey code loads only when a user uses a passkey. Add `@simplewebauthn/browser` to your app
to use passkeys.

## The host contract

Your server must give these endpoints. Each one uses the session cookie.

| Request               | Body                                   | Answer                                                |
| --------------------- | -------------------------------------- | ----------------------------------------------------- |
| `GET {me}`            |                                        | 200 with `{ id, name, email, method }`, or 401        |
| `GET {signIn}`        | Query: `returnTo`                      | Your sign-in page, if `signInRoute` is not set        |
| `POST {signIn}`       | A form: `username`, `password`, `next` | 2xx, 401 for a wrong password, 429 for too many       |
| `POST {signOut}`      |                                        | 2xx                                                   |
| `POST {base}/options` | `{ kind: 'sign-in' \| 'add' }`         | The WebAuthn options, as JSON                         |
| `POST {base}/verify`  | `{ kind, response, name? }`            | 2xx. For `add`, the new passkey                       |
| `GET {base}`          |                                        | The passkeys: `[{ id, name, createdAt, lastUsedAt }]` |
| `DELETE {base}/{id}`  |                                        | 2xx                                                   |

- Send `Retry-After` with a 429. The form then shows the wait in minutes.
- Answer with a status, not a redirect. The adapter does not follow a redirect.

## What your server must do

The adapter cannot make the session safe alone. Do each of these on the server.

**Cross-site requests**

- Refuse each request that is not a `GET` and has no `X-Requested-With: joinery-auth`
  header. This includes `{signIn}` and `{signOut}`. A form on another site cannot send this
  header.
- Also check `Origin`, or `Sec-Fetch-Site: same-origin`.
- Do not allow `X-Requested-With` in a CORS policy that sends credentials to other origins.
- If your framework has a CSRF token (Rails, Django), keep it. Send it with the `fetch`
  option of `cookieAdapter`.

**The session cookie**

- Set the cookie with `Secure`, `HttpOnly` and `SameSite=Lax` (or `Strict`). Use the
  `__Host-` prefix.
- Make a new session ID after each sign-in, with a password or a passkey.
- Send `Cache-Control: no-store` with the answer of `{me}`.

**The return path**

- Check `next` and `returnTo` on the server too. Accept only a local path that starts with
  one `/`.

**Passkeys**

- Keep the challenge of `{base}/options` in the session. Use it one time only, give it a short
  life, and bind it to its `kind`. Do not trust the `kind` that `{base}/verify` gets.
- Check the origin, the RP ID and the user verification of each answer.
- Give `GET {base}` and `DELETE {base}/{id}` the passkeys of the signed-in user only.
- Accept `add` only from a signed-in session. If you can, ask for a recent sign-in too. Thus,
  a stolen session cannot add a passkey of the thief.

<Example @name="auth-passkey-list" @title="Passkeys" />
