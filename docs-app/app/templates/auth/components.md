# Components

Each component reads the session of the app, `session(this)`. Configure it before they render.

## Sign In Form

`SignInForm` shows the fields of the adapter. A cookie adapter gets a user name, a password and,
with passkeys, a passkey button. A redirect adapter gets one "Continue with" button.

<Example @name="auth-sign-in-form" @title="Sign In Form" />

| Argument       | Type                         | Default                     |
| -------------- | ---------------------------- | --------------------------- |
| `@returnTo`    | `string`                     | `/`                         |
| `@title`       | `string`                     | `Sign in`                   |
| `@description` | `string`                     |                             |
| `@onSignedIn`  | `(returnTo: string) => void` | A transition to `@returnTo` |
| `@name`        | `string`                     |                             |

Put links, such as "Forgot your password?", in the `footer` block. After a sign-out in another
tab, the form says so above the fields.

The guard sends the user to your sign-in route with a `returnTo` query param. Give it to the
form, so the user goes back to the page they asked for:

```ts
// app/controllers/login.ts
import Controller from '@ember/controller'

export default class LoginController extends Controller {
  queryParams = ['returnTo']
  returnTo = '/'
}
```

```gts
// app/templates/login.gts
import { SignInForm } from '@ember-joinery/auth'

<template><SignInForm @returnTo={{@controller.returnTo}} /></template>
```

The form checks the path. Any value that is not a local path becomes `/`.

## Sign In Button

`SignInButton` starts the sign-in of the adapter. Its text is "Continue with" and the name of the
provider, or "Sign in" for a cookie adapter. Its arguments are `@returnTo`, `@label`, `@variant`
and `@size`.

## User Menu

`UserMenu` shows the user and a menu with Sign out. Give it `@onPasskeys` to add a Passkeys
item. The item shows only for a cookie adapter with passkeys. Signed out, it is a Sign in
button. On the server, it is a skeleton.

<Example @name="auth-user-menu" @title="User Menu" />

## Passkey List

`PasskeyList` lists the passkeys of the user. The user can add one and remove one. It renders
nothing when the adapter has no passkeys.

<Example @name="auth-passkey-list" @title="Passkey List" />

## Auth Callback

`AuthCallback` is the page of the callback route. It completes the sign-in, then goes to the
return path. See [The callback route](/auth/adapters.md#the-callback-route) for its example.

## Text

All the text is in `messages`. Translate it as you translate the text of other Joinery
components. See [Internationalization](/internationalization/index.md).
