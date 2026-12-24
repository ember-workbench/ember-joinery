import { module, test } from 'qunit'
import { setupRenderingTest, setupTest } from 'test-app/tests/helpers'
import { click, render, settled, triggerKeyEvent, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import type Transition from '@ember/routing/transition'
import type { SessionState } from '@ember-joinery/auth'
import {
  AuthError,
  AuthCallback,
  DEMO_USER,
  memoryAdapter,
  type MemoryAdapter,
  PasskeyList,
  SignInForm,
  UserMenu,
  requireSignIn,
  session,
} from '@ember-joinery/auth'
import {
  AuthCallbackHarness,
  PasskeyListHarness,
  SignInFormHarness,
  UserMenuHarness,
} from '@ember-joinery/auth/test-support'

const flush = () => new Promise(resolve => setTimeout(resolve, 0)).then(() => settled())

module('Integration | auth | Session (FR-5, FR-6)', function (hooks) {
  setupTest(hooks)

  test('on the server the state stays unknown, and the adapter is not asked', async function (assert) {
    const adapter = memoryAdapter({ user: DEMO_USER })
    let asked = 0
    const state = adapter.state
    adapter.state = () => (asked++, state())
    const s = session(this.owner).configure(adapter, { server: true })
    await s.ready
    assert.deepEqual(s.state, { status: 'unknown' })
    assert.strictEqual(asked, 0)
  })

  test('in the browser it checks the state and follows the adapter', async function (assert) {
    const adapter = memoryAdapter()
    const s = session(this.owner).configure(adapter, { server: false })
    await s.ready
    assert.strictEqual(s.state.status, 'signed-out')
    adapter.signInAs(DEMO_USER)
    await flush()
    assert.strictEqual(s.user?.name, 'Joe Gaudet')
  })

  test('a sign-out in another tab makes this tab signed out, with signedOutElsewhere', async function (assert) {
    const channel = `auth-test-${Math.random()}`
    const here = session(this.owner).configure(memoryAdapter({ user: DEMO_USER }), {
      server: false,
      channel,
    })
    await here.ready
    const otherTab = new BroadcastChannel(channel)
    otherTab.postMessage({ type: 'signed-out' })
    await new Promise(resolve => setTimeout(resolve, 50))
    otherTab.close()
    assert.strictEqual(here.state.status, 'signed-out')
    assert.true(here.signedOutElsewhere)
  })
})

module('Integration | auth | Session order of results (FR-6)', function (hooks) {
  setupTest(hooks)

  test('a check that started before a sign-out in another tab does not undo it', async function (assert) {
    const channel = `auth-test-${Math.random()}`
    const adapter = memoryAdapter({ user: DEMO_USER })
    const s = session(this.owner).configure(adapter, { server: false, channel })
    await s.ready
    let answer: (state: SessionState) => void = () => {}
    adapter.state = () => new Promise(resolve => (answer = resolve))
    const late = s.refresh()
    const otherTab = new BroadcastChannel(channel)
    otherTab.postMessage({ type: 'signed-out' })
    await new Promise(resolve => setTimeout(resolve, 50))
    otherTab.close()
    answer({ status: 'signed-in', user: DEMO_USER })
    await late
    assert.strictEqual(s.state.status, 'signed-out')
    assert.true(s.signedOutElsewhere)
  })
})

module('Integration | auth | requireSignIn (FR-10, FR-5)', function (hooks) {
  setupTest(hooks)

  const transitions: unknown[][] = []
  // As the real router: urlFor adds the location's prefix, the rootURL for a history location
  // or `#` for a hash location.
  let prefix = '/joinery/demo'
  hooks.beforeEach(function () {
    transitions.length = 0
    prefix = '/joinery/demo'
    const registry = this.owner as typeof this.owner & { unregister(name: string): void }
    registry.unregister('service:router')
    const router = {
      currentURL: '/',
      rootURL: '/joinery/demo/',
      urlFor(name: string, ...models: unknown[]) {
        models.pop() // the query params
        return `${prefix}/${name.replace('.', '/')}/${models.join('/')}`
      },
      transitionTo(...args: unknown[]) {
        transitions.push(args)
      },
    }
    this.owner.register('service:router', router, { instantiate: false })
  })

  const transition = () => {
    const t = {
      aborted: false,
      abort() {
        t.aborted = true
      },
      to: {
        name: 'studio.posts',
        paramNames: ['slug'],
        params: { slug: 'valparaiso' },
        queryParams: {},
        parent: { name: 'studio', paramNames: [], params: {}, queryParams: {}, parent: null },
      },
    }
    return t
  }

  test('a signed-out user goes to the sign-in route with returnTo', async function (assert) {
    session(this.owner).configure(memoryAdapter(), { server: false, signInRoute: 'login' })
    const t = transition()
    await requireSignIn(this.owner, t as unknown as Transition)
    assert.true(t.aborted)
    assert.deepEqual(transitions, [
      ['login', { queryParams: { returnTo: '/studio/posts/valparaiso' } }],
    ])
  })

  test('with a hash location, the return path has no #', async function (assert) {
    prefix = '#'
    session(this.owner).configure(memoryAdapter(), { server: false, signInRoute: 'login' })
    await requireSignIn(this.owner, transition() as unknown as Transition)
    assert.deepEqual(transitions, [
      ['login', { queryParams: { returnTo: '/studio/posts/valparaiso' } }],
    ])
  })

  test('when the first check fails, the state stays unknown and the guard lets the user pass', async function (assert) {
    const adapter = memoryAdapter()
    adapter.state = () => Promise.reject(new Error('offline'))
    session(this.owner).configure(adapter, { server: false, signInRoute: 'login' })
    const t = transition()
    await requireSignIn(this.owner, t as unknown as Transition)
    assert.false(t.aborted)
    assert.deepEqual(transitions, [])
  })

  test('session.signIn goes to the sign-in route when there is one', async function (assert) {
    const adapter = memoryAdapter()
    const s = session(this.owner).configure(adapter, { server: false, signInRoute: 'login' })
    await s.signIn('/studio/posts')
    assert.deepEqual(transitions, [['login', { queryParams: { returnTo: '/studio/posts' } }]])
    assert.deepEqual(adapter.signIns, [])
  })

  test('with no sign-in route, it starts the sign-in of the adapter', async function (assert) {
    const adapter = memoryAdapter({ transport: 'bearer' })
    session(this.owner).configure(adapter, { server: false })
    await requireSignIn(this.owner, transition() as unknown as Transition)
    assert.deepEqual(adapter.signIns, ['/studio/posts/valparaiso'])
  })

  test('a signed-in user passes', async function (assert) {
    session(this.owner).configure(memoryAdapter({ user: DEMO_USER }), {
      server: false,
      signInRoute: 'login',
    })
    const t = transition()
    await requireSignIn(this.owner, t as unknown as Transition)
    assert.false(t.aborted)
    assert.deepEqual(transitions, [])
  })

  test('on the server it does nothing', async function (assert) {
    session(this.owner).configure(memoryAdapter(), { server: true, signInRoute: 'login' })
    const t = transition()
    await requireSignIn(this.owner, t as unknown as Transition)
    assert.false(t.aborted)
    assert.deepEqual(transitions, [])
  })
})

module('Integration | auth | SignInForm (FR-8, FR-9, NFR-1)', function (hooks) {
  setupRenderingTest(hooks)

  let adapter: MemoryAdapter
  let signedInTo: string[]
  const done = (path: string) => void signedInTo.push(path)

  hooks.beforeEach(function () {
    adapter = memoryAdapter()
    signedInTo = []
    session(this.owner).configure(adapter, { server: false })
  })

  test('it has the passkey button and fields that a password manager can fill', async function (assert) {
    await render(
      <template><SignInForm @title="Sign in to the studio" @onSignedIn={{done}} /></template>,
    )
    const form = new SignInFormHarness()
    assert.strictEqual(form.title, 'Sign in to the studio')
    assert.true(form.hasPasskeyButton)
    assert.strictEqual(form.usernameInput.autocomplete, 'username webauthn')
    assert.strictEqual(form.passwordInput.autocomplete, 'current-password')
    assert.strictEqual(form.usernameInput.labels?.[0]?.textContent?.trim(), 'User name')
    await a11yAudit()
  })

  test('a password sign-in calls onSignedIn with a safe return path', async function (assert) {
    await render(
      <template><SignInForm @returnTo="//evil.example" @onSignedIn={{done}} /></template>,
    )
    await new SignInFormHarness().signIn('joe', 'secret')
    assert.deepEqual(signedInTo, ['/'])
    assert.true(session(this.owner).isSignedIn)
    await a11yAudit()
  })

  test('a wrong password shows the alert, keeps the user name and empties the password', async function (assert) {
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    await form.signIn('joe', 'nope')
    assert.strictEqual(form.error, 'The user name or password is not correct.')
    assert.dom('[data-test-jn-part="sign-in-error"]').hasAttribute('role', 'alert')
    assert.strictEqual(form.usernameInput.value, 'joe')
    assert.strictEqual(form.passwordInput.value, '')
    assert.deepEqual(signedInTo, [])
    await a11yAudit()
  })

  test('a rate limit shows "Too many tries" with the wait in minutes', async function (assert) {
    adapter.rateLimitFor = 900
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    await form.signIn('joe', 'secret')
    assert.strictEqual(form.error, 'Too many tries.')
    assert.strictEqual(form.errorDescription, 'Try again in 15 minutes, or use your passkey.')
    await a11yAudit()
  })

  test('the harness waits for a sign-in that answers late', async function (assert) {
    const signIn = adapter.signInWithPassword
    adapter.signInWithPassword = (...args) =>
      new Promise((resolve, reject) => setTimeout(() => signIn(...args).then(resolve, reject), 30))
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    await form.signIn('joe', 'nope')
    assert.strictEqual(form.error, 'The user name or password is not correct.')
    await a11yAudit()
  })

  test('after a sign-out in another tab it says so (FR-6)', async function (assert) {
    session(this.owner).signedOutElsewhere = true
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    assert
      .dom('[data-test-jn-part="signed-out-elsewhere"]')
      .hasAttribute('role', 'status')
      .includesText('You signed out in another tab.')
    await a11yAudit()
  })

  test('it follows a new adapter', async function (assert) {
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    assert.true(form.hasPasswordFields)
    session(this.owner).configure(memoryAdapter({ transport: 'bearer', provider: 'Auth0' }), {
      server: false,
    })
    await settled()
    assert.false(form.hasPasswordFields)
    assert.strictEqual(form.signInButton.text, 'Continue with Auth0')
    await a11yAudit()
  })

  test('a passkey sign-in shows the waiting status, then signs in', async function (assert) {
    adapter.nextPasskey = 'wait'
    await render(<template><SignInForm @returnTo="/studio/posts" @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    // Not awaited: the test waiter holds settled() until the prompt ends.
    const clicked = click('[data-test-jn-part="passkey"]')
    await waitUntil(() => form.isWaitingForPasskey)
    assert.dom('[data-test-jn-part="passkey-status"]').hasAttribute('role', 'status')
    adapter.endPasskeyPrompt()
    await clicked
    assert.false(form.isWaitingForPasskey)
    assert.deepEqual(signedInTo, ['/studio/posts'])
    await a11yAudit()
  })

  test('a closed passkey prompt shows no error', async function (assert) {
    adapter.nextPasskey = 'cancel'
    await render(<template><SignInForm @onSignedIn={{done}} /></template>)
    const form = new SignInFormHarness()
    await form.signInWithPasskey()
    assert.strictEqual(form.error, '')
    assert.false(form.isWaitingForPasskey)
    assert.deepEqual(signedInTo, [])
    await a11yAudit()
  })

  test('with a redirect adapter it shows one "Continue with" button', async function (assert) {
    const redirect = memoryAdapter({ transport: 'bearer', provider: 'Auth0' })
    session(this.owner).configure(redirect, { server: false })
    await render(<template><SignInForm @returnTo="/studio/posts" /></template>)
    const form = new SignInFormHarness()
    assert.false(form.hasPasswordFields)
    assert.strictEqual(form.signInButton.text, 'Continue with Auth0')
    await form.signInButton.click()
    assert.deepEqual(redirect.signIns, ['/studio/posts'])
    await a11yAudit()
  })
})

module('Integration | auth | UserMenu (FR-10, FR-5, NFR-1)', function (hooks) {
  setupRenderingTest(hooks)

  test('signed in: the menu has the user and Sign out, with the menu button keyboard pattern', async function (assert) {
    const adapter = memoryAdapter({ user: DEMO_USER })
    await session(this.owner).configure(adapter, { server: false }).ready
    const passkeys = () => {}
    await render(<template><UserMenu @onPasskeys={{passkeys}} /></template>)
    const menu = new UserMenuHarness()
    assert.strictEqual(menu.trigger.textContent?.trim().replace(/\s+/g, ' '), 'JG Joe Gaudet')
    assert.strictEqual(
      menu.trigger.querySelector('[aria-hidden="true"]')?.textContent?.trim(),
      'JG',
    )
    await menu.openWithKeyboard('Enter')
    assert.true(menu.isOpen)
    assert.deepEqual(menu.items, ['Passkeys', 'Sign out'])
    assert.strictEqual(document.activeElement?.textContent?.trim(), 'Passkeys')
    await triggerKeyEvent(document.activeElement as HTMLElement, 'keydown', 'ArrowDown')
    assert.strictEqual(document.activeElement?.textContent?.trim(), 'Sign out')
    await a11yAudit()
    await triggerKeyEvent(document.activeElement as HTMLElement, 'keydown', 'Escape')
    assert.false(menu.isOpen)
    assert.strictEqual(document.activeElement, menu.trigger)
    // The Avatar's initials are under 4.5:1 upstream; the Avatar test says why. The audit
    // checks the contrast of all the rest.
    await a11yAudit({ rules: { 'color-contrast': { enabled: false } } })
    await a11yAudit(
      { include: [['#ember-testing-container']], exclude: [['[data-slot="avatar-fallback"]']] },
      { runOnly: ['color-contrast'] },
    )
  })

  test('the Passkeys item is only for an adapter with passkeys', async function (assert) {
    const adapter = memoryAdapter({ transport: 'bearer', user: DEMO_USER })
    await session(this.owner).configure(adapter, { server: false }).ready
    const passkeys = () => {}
    await render(<template><UserMenu @onPasskeys={{passkeys}} /></template>)
    const menu = new UserMenuHarness()
    await menu.open()
    assert.deepEqual(menu.items, ['Sign out'])
    await a11yAudit()
  })

  test('Sign out signs out, and the menu becomes the Sign in button', async function (assert) {
    const adapter = memoryAdapter({ user: DEMO_USER })
    await session(this.owner).configure(adapter, { server: false }).ready
    await render(<template><UserMenu /></template>)
    await new UserMenuHarness().signOut()
    await flush()
    assert.false(new UserMenuHarness().exists)
    assert.dom('[data-test-jn="button"][data-test-jn-name="sign-in"]').hasText('Sign in')
    await a11yAudit()
  })

  test('unknown (a server render): a skeleton with a status name, not Sign in', async function (assert) {
    session(this.owner).configure(memoryAdapter({ user: DEMO_USER }), { server: true })
    await render(<template><UserMenu /></template>)
    assert
      .dom('[data-test-jn="skeleton"][data-test-jn-name="user-menu-loading"]')
      .hasAttribute('role', 'status')
    assert.dom('[data-test-jn-name="sign-in"]').doesNotExist()
    await a11yAudit()
  })
})

module('Integration | auth | PasskeyList (FR-9, NFR-1)', function (hooks) {
  setupRenderingTest(hooks)

  test('empty, then a passkey added with the New badge, then removed', async function (assert) {
    const adapter = memoryAdapter({ user: DEMO_USER })
    await session(this.owner).configure(adapter, { server: false }).ready
    await render(<template><PasskeyList /></template>)
    const list = new PasskeyListHarness()
    assert.true(list.isEmpty)
    await a11yAudit()
    await list.add()
    assert.deepEqual(list.names, ['iCloud Keychain'])
    assert.deepEqual(list.newNames, ['iCloud Keychain'])
    assert.false(list.isEmpty)
    await list.remove('iCloud Keychain')
    assert.deepEqual(list.names, [])
    await a11yAudit()
  })

  test('a failed remove shows the error and keeps the passkey', async function (assert) {
    const adapter = memoryAdapter({
      user: DEMO_USER,
      passkeyList: [{ id: 'pk1', name: '1Password', createdAt: '2026-12-08', lastUsedAt: null }],
    })
    adapter.removePasskey = () => Promise.reject(new AuthError('network', 'offline'))
    await session(this.owner).configure(adapter, { server: false }).ready
    await render(<template><PasskeyList /></template>)
    const list = new PasskeyListHarness()
    await list.remove('1Password')
    assert.true(list.hasError)
    assert.deepEqual(list.names, ['1Password'])
    await a11yAudit()
  })

  test('on the server it does not ask for the passkeys, and shows no error (FR-5)', async function (assert) {
    const adapter = memoryAdapter({ user: DEMO_USER })
    let asked = 0
    adapter.listPasskeys = async () => (asked++, [])
    session(this.owner).configure(adapter, { server: true })
    await render(<template><PasskeyList /></template>)
    assert.strictEqual(asked, 0)
    assert.false(new PasskeyListHarness().hasError)
    await a11yAudit()
  })

  test('a cancelled prompt shows "No passkey was added" and adds nothing', async function (assert) {
    const adapter = memoryAdapter({
      user: DEMO_USER,
      passkeyList: [
        { id: 'pk1', name: '1Password', createdAt: '2026-12-08', lastUsedAt: '2026-12-08' },
      ],
    })
    adapter.nextPasskey = 'cancel'
    await session(this.owner).configure(adapter, { server: false }).ready
    await render(<template><PasskeyList /></template>)
    const list = new PasskeyListHarness()
    await list.add()
    assert.true(list.wasCancelled)
    assert.deepEqual(list.names, ['1Password'])
    await a11yAudit()
  })

  test('with no passkeys on the adapter it renders nothing', async function (assert) {
    await session(this.owner).configure(memoryAdapter({ passkeys: false }), { server: false }).ready
    await render(<template><PasskeyList /></template>)
    assert.false(new PasskeyListHarness().exists)
    await a11yAudit()
  })
})

module('Integration | auth | AuthCallback (FR-7)', function (hooks) {
  setupRenderingTest(hooks)

  test('it completes the sign-in and goes to the return path', async function (assert) {
    const adapter = memoryAdapter({ transport: 'bearer' })
    session(this.owner).configure(adapter, { server: false })
    const went: string[] = []
    const go = (path: string) => void went.push(path)
    await render(<template><AuthCallback @onSignedIn={{go}} /></template>)
    assert.deepEqual(went, ['/studio/posts'])
    await a11yAudit()
  })

  test('a provider error shows its text as plain text, with Try again', async function (assert) {
    const adapter = memoryAdapter({ transport: 'bearer', provider: 'Auth0' })
    adapter.callbackError = new AuthError('provider', '<b>the user cancelled the sign-in</b>', {
      providerCode: 'access_denied',
    })
    session(this.owner).configure(adapter, { server: false })
    await render(<template><AuthCallback /></template>)
    const callback = new AuthCallbackHarness()
    assert.strictEqual(
      callback.reason,
      'Auth0 said: “access_denied: <b>the user cancelled the sign-in</b>”.',
    )
    assert.dom('[data-test-jn-part="reason"] b').doesNotExist()
    await a11yAudit()
    await callback.tryAgain()
    assert.deepEqual(adapter.signIns, ['/'])
    await a11yAudit()
  })

  test('an old link shows its own message', async function (assert) {
    const adapter = memoryAdapter({ transport: 'bearer' })
    adapter.callbackError = new AuthError('provider', 'invalid grant', {
      providerCode: 'invalid_grant',
    })
    session(this.owner).configure(adapter, { server: false })
    await render(<template><AuthCallback /></template>)
    assert.strictEqual(
      new AuthCallbackHarness().reason,
      'This sign-in link is old or was used before. Start again.',
    )
    await a11yAudit()
  })
})
