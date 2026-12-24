import { module, test } from 'qunit'
import { setupTest } from 'test-app/tests/helpers'
import {
  auth0Adapter,
  clerkAdapter,
  cookieAdapter,
  firebaseAdapter,
  oidcAdapter,
  simpleAuthAdapter,
  supabaseAdapter,
  workosAdapter,
  type AuthAdapter,
} from '@ember-joinery/auth'
import {
  fakeAuth0,
  fakeClerk,
  fakeFirebase,
  fakeHost,
  fakeSimpleAuth,
  fakeSupabase,
  fakeUserManager,
  fakeWorkOS,
} from './-fakes.ts'

/**
 * A copy of `SessionBridge` from `@benchdog-ts/ember` (packages/ember/src/authz/bridges.ts of
 * the Benchdog repo). Joinery does not depend on Benchdog, so the type test uses this copy.
 * When Benchdog changes the interface, change this copy too.
 */
interface SessionBridge {
  token(): Promise<string | null>
  subscribe(listener: () => void): () => void
  signIn?(): Promise<void> | void
  signOut?(): Promise<void> | void
}

interface Case {
  name: string
  make(): { adapter: AuthAdapter; signInAtProvider(): Promise<void> }
}

const host = () => {
  const h = fakeHost()
  const adapter = cookieAdapter({
    me: '/studio/me',
    signIn: '/studio/login',
    signOut: '/studio/logout',
    fetch: h.fetch,
  })
  return {
    adapter,
    async signInAtProvider() {
      await adapter.signInWithPassword('joe', 'secret')
    },
  }
}

const CASES: Case[] = [
  {
    name: 'auth0',
    make: () => {
      const f = fakeAuth0()
      const adapter = auth0Adapter(f.sdk)
      return {
        adapter,
        // An Auth0 sign-in completes in the callback route, which calls handleCallback.
        signInAtProvider: async () => {
          await adapter.handleCallback?.(
            new URL('https://app.example/auth/callback?code=c&state=s'),
          )
        },
      }
    },
  },
  {
    name: 'oidc',
    make: () => {
      const f = fakeUserManager()
      return { adapter: oidcAdapter(f.sdk), signInAtProvider: () => f.signInAtProvider() }
    },
  },
  {
    name: 'clerk',
    make: () => {
      const f = fakeClerk()
      return { adapter: clerkAdapter(f.sdk), signInAtProvider: () => f.signInAtProvider() }
    },
  },
  {
    name: 'supabase',
    make: () => {
      const f = fakeSupabase()
      return { adapter: supabaseAdapter(f.sdk), signInAtProvider: () => f.signInAtProvider() }
    },
  },
  {
    name: 'firebase',
    make: () => {
      const f = fakeFirebase()
      return { adapter: firebaseAdapter(f.sdk), signInAtProvider: () => f.signInAtProvider() }
    },
  },
  {
    name: 'workos',
    make: () => {
      const f = fakeWorkOS()
      const adapter = workosAdapter(f.sdk)
      return {
        adapter,
        async signInAtProvider() {
          await f.signInAtProvider()
          await adapter.handleCallback?.(new URL('https://app.example/auth/callback?code=c'))
        },
      }
    },
  },
  {
    name: 'simple-auth',
    make: () => {
      const f = fakeSimpleAuth()
      return { adapter: simpleAuthAdapter(f.sdk), signInAtProvider: () => f.signInAtProvider() }
    },
  },
  { name: 'cookie', make: host },
]

module('Integration | auth | the adapter contract', function (hooks) {
  setupTest(hooks)

  // A compile-time check: each adapter is assignable to Benchdog's SessionBridge (FR-1).
  const bridges: SessionBridge[] = CASES.map(c => c.make().adapter)
  void bridges

  for (const c of CASES) {
    module(c.name, function () {
      test('it starts signed out, with no token', async function (assert) {
        const { adapter } = c.make()
        assert.true(['bearer', 'cookie'].includes(adapter.transport), 'a known transport')
        assert.deepEqual(await adapter.state(), { status: 'signed-out' })
        assert.strictEqual(await adapter.token(), null)
      })

      test('a sign-in at the provider makes it signed in, with a user, and tells listeners', async function (assert) {
        const { adapter, signInAtProvider } = c.make()
        let heard = 0
        const stop = adapter.subscribe(() => heard++)
        await signInAtProvider()
        const state = await adapter.state()
        assert.strictEqual(state.status, 'signed-in')
        if (state.status === 'signed-in') {
          assert.ok(state.user.id, 'the user has an id')
          assert.strictEqual(typeof state.user.name, 'string', 'the user has a name')
        }
        assert.true(heard > 0, 'a listener heard the change')
        const token = await adapter.token()
        if (adapter.transport === 'bearer') assert.ok(token, 'a bearer adapter gives a token')
        else assert.strictEqual(token, null, 'a cookie adapter never gives a token')
        stop()
      })

      test('sign-out makes it signed out and tells listeners', async function (assert) {
        const { adapter, signInAtProvider } = c.make()
        await signInAtProvider()
        let heard = 0
        const stop = adapter.subscribe(() => heard++)
        await adapter.signOut()
        assert.deepEqual(await adapter.state(), { status: 'signed-out' })
        assert.strictEqual(await adapter.token(), null)
        assert.true(heard > 0, 'a listener heard the sign-out')
        stop()
      })

      test('a listener that unsubscribed hears nothing', async function (assert) {
        const { adapter, signInAtProvider } = c.make()
        let heard = 0
        adapter.subscribe(() => heard++)()
        await signInAtProvider()
        assert.strictEqual(heard, 0)
      })
    })
  }
})
