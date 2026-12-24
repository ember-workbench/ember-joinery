# Testing

`@ember-joinery/auth/test-support` has a harness for each component. `@ember-joinery/auth` has
`memoryAdapter`, an adapter that keeps its session in memory.

```gts
import { module, test } from 'qunit'
import { setupRenderingTest } from 'my-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SignInForm, memoryAdapter, session } from '@ember-joinery/auth'
import { SignInFormHarness } from '@ember-joinery/auth/test-support'

const done = () => {}

module('Integration | sign-in', function (hooks) {
  setupRenderingTest(hooks)

  test('a wrong password shows the error', async function () {
    session(this.owner).configure(memoryAdapter(), { server: false })
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    await form.signIn('joe', 'wrong')
    await form.read('error').should.equal('The user name or password is not correct.')
    await a11yAudit()
  })
})
```

## The memory adapter

`memoryAdapter(options)` acts as a cookie adapter with passkeys. With `transport: 'bearer'`, it
acts as a redirect provider.

| Option or member | Use                                                     |
| ---------------- | ------------------------------------------------------- |
| `user`           | Start signed in as this user, for example `DEMO_USER`.  |
| `password`       | The password that signs in. Default `secret`.           |
| `passkeyList`    | The passkeys at the start.                              |
| `signInAs(user)` | Sign in, as the provider does.                          |
| `nextPasskey`    | `ok`, `cancel`, or `wait` until `endPasskeyPrompt()`.   |
| `rateLimitFor`   | The `Retry-After` seconds of the next password sign-in. |
| `callbackError`  | The error of the next callback.                         |
| `signIns`        | The return paths that `signIn` got.                     |

## The harnesses

| Harness               | Reads                                                       | Does                                            |
| --------------------- | ----------------------------------------------------------- | ----------------------------------------------- |
| `SignInFormHarness`   | `title`, `error`, `errorDescription`, `isWaitingForPasskey` | `signIn(user, password)`, `signInWithPasskey()` |
| `UserMenuHarness`     | `userName`, `items`, `isOpen`                               | `open()`, `select(label)`, `signOut()`          |
| `PasskeyListHarness`  | `names`, `newNames`, `isEmpty`, `wasCancelled`, `hasError`  | `add()`, `remove(name)`                         |
| `AuthCallbackHarness` | `isWorking`, `reason`                                       | `tryAgain()`                                    |

`UserMenuHarness` is a `DropdownMenuHarness`, so it has the keyboard methods of a menu too.

## The server

To test the server render, configure the session with `{ server: true }`. The state then stays
`unknown`, and the guard does nothing.
