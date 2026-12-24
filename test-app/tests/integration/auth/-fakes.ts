/**
 * Fake SDK objects for the contract suite. Each one keeps its session in memory and has only
 * the methods that its adapter calls, so a test can sign a user in or out "at the provider".
 */
import type {
  Auth0ClientLike,
  ClerkLike,
  FirebaseAuthLike,
  SimpleAuthSessionLike,
  SupabaseLike,
  UserManagerLike,
  WorkOSClientLike,
} from '@ember-joinery/auth'

type Listener = () => void

export interface FakeProvider<SDK> {
  sdk: SDK
  /** Signs a user in at the provider, as a completed sign-in flow does. */
  signInAtProvider(): Promise<void>
  /** Expires the current token, so the next read must renew it. */
  expire(): void
  /** How many times the adapter asked the provider to start a sign-in. */
  signInStarts: unknown[]
}

let tokens = 0
const nextToken = () => `token-${++tokens}`

export function fakeAuth0(): FakeProvider<Auth0ClientLike> {
  let user: { sub: string; name: string; email: string } | undefined
  let token: string | undefined
  let expired = false
  const signInStarts: unknown[] = []
  const sdk: Auth0ClientLike = {
    isAuthenticated: async () => user !== undefined,
    getUser: async () => user,
    async getTokenSilently(options) {
      if (!user) throw Object.assign(new Error('login_required'), { error: 'login_required' })
      if (expired || options?.cacheMode === 'off') {
        expired = false
        token = nextToken()
      }
      return token as string
    },
    async loginWithRedirect(options) {
      signInStarts.push(options?.appState)
    },
    async handleRedirectCallback(url) {
      if (new URL(url ?? location.href).searchParams.get('error')) {
        throw Object.assign(new Error('the user cancelled the sign-in'), {
          error: 'access_denied',
          error_description: 'the user cancelled the sign-in',
        })
      }
      user = { sub: 'auth0|joe', name: 'Joe Gaudet', email: 'joe@example.com' }
      token = nextToken()
      return { appState: { returnTo: '/studio/posts' } }
    },
    async logout() {
      user = undefined
      token = undefined
    },
  }
  return {
    sdk,
    signInStarts,
    async signInAtProvider() {
      await sdk.handleRedirectCallback('https://app.example/auth/callback?code=c&state=s')
    },
    expire: () => (expired = true),
  }
}

export function fakeUserManager(): FakeProvider<UserManagerLike> {
  type User = Awaited<ReturnType<UserManagerLike['getUser']>>
  let user: User = null
  let silentFails = false
  const loaded = new Set<Listener>()
  const unloaded = new Set<Listener>()
  const signInStarts: unknown[] = []
  const make = (): NonNullable<User> => ({
    access_token: nextToken(),
    expired: false,
    profile: { sub: 'okta|joe', name: 'Joe Gaudet', email: 'joe@example.com' },
    state: { returnTo: '/studio/posts' },
  })
  const sdk: UserManagerLike = {
    getUser: async () => user,
    async signinRedirect(args) {
      signInStarts.push(args?.state)
    },
    async signinRedirectCallback() {
      user = make()
      for (const l of [...loaded]) l()
      return user
    },
    async signinSilent() {
      if (silentFails) throw new Error('login_required')
      user = make()
      for (const l of [...loaded]) l()
      return user
    },
    // As oidc-client-ts: it removes the user, then the page goes to the issuer, so the
    // promise never settles.
    signoutRedirect() {
      user = null
      for (const l of [...unloaded]) l()
      return new Promise<void>(() => {})
    },
    events: {
      addUserLoaded: fn => loaded.add(fn),
      removeUserLoaded: fn => loaded.delete(fn),
      addUserUnloaded: fn => unloaded.add(fn),
      removeUserUnloaded: fn => unloaded.delete(fn),
    },
  }
  return {
    sdk,
    signInStarts,
    async signInAtProvider() {
      await sdk.signinRedirectCallback('https://app.example/auth/callback?code=c')
    },
    expire() {
      if (user) user = { ...user, expired: true }
    },
    // Not in the interface: lets a test make the silent renew fail.
    ...{ failSilent: () => (silentFails = true) },
  } as FakeProvider<UserManagerLike> & { failSilent(): void }
}

export function fakeClerk(): FakeProvider<ClerkLike> {
  const listeners = new Set<Listener>()
  let token = nextToken()
  let expired = false
  const signInStarts: unknown[] = []
  const sdk: ClerkLike = {
    session: null,
    user: null,
    addListener(fn) {
      listeners.add(fn)
      return () => listeners.delete(fn)
    },
    async redirectToSignIn(options) {
      signInStarts.push(options)
    },
    async signOut() {
      sdk.session = null
      sdk.user = null
      for (const l of [...listeners]) l()
    },
  }
  return {
    sdk,
    signInStarts,
    async signInAtProvider() {
      sdk.user = {
        id: 'user_joe',
        fullName: 'Joe Gaudet',
        primaryEmailAddress: { emailAddress: 'joe@example.com' },
        imageUrl: '',
      }
      sdk.session = {
        async getToken(options) {
          if (expired || options?.skipCache) {
            expired = false
            token = nextToken()
          }
          return token
        },
      }
      for (const l of [...listeners]) l()
    },
    expire: () => (expired = true),
  }
}

export function fakeSupabase(): FakeProvider<SupabaseLike> {
  type Session = { access_token: string; user: { id: string; email?: string } }
  let session: Session | null = null
  const listeners = new Set<(event: string) => void>()
  const emit = (event: string) => {
    for (const l of [...listeners]) l(event)
  }
  const sdk: SupabaseLike = {
    auth: {
      getSession: async () => ({ data: { session } }),
      async refreshSession() {
        if (!session) return { data: { session: null }, error: new Error('no session') }
        session = { ...session, access_token: nextToken() }
        emit('TOKEN_REFRESHED')
        return { data: { session }, error: null }
      },
      onAuthStateChange(fn) {
        listeners.add(fn)
        return { data: { subscription: { unsubscribe: () => listeners.delete(fn) } } }
      },
      async signOut() {
        session = null
        emit('SIGNED_OUT')
        return { error: null }
      },
    },
  }
  return {
    sdk,
    signInStarts: [],
    async signInAtProvider() {
      session = { access_token: nextToken(), user: { id: 'sb-joe', email: 'joe@example.com' } }
      emit('SIGNED_IN')
    },
    expire() {},
  }
}

/**
 * `stored`: a user signed in before this page load. As Firebase does, `currentUser` stays null
 * until `authStateReady()` settles, after it reads the user from storage.
 */
export function fakeFirebase(stored = false): FakeProvider<FirebaseAuthLike> {
  const listeners = new Set<Listener>()
  let token = nextToken()
  let expired = false
  let restore: Promise<void> | undefined
  const user = (): NonNullable<FirebaseAuthLike['currentUser']> => ({
    uid: 'fb-joe',
    displayName: 'Joe Gaudet',
    email: 'joe@example.com',
    photoURL: null,
    async getIdToken(force) {
      if (expired || force) {
        expired = false
        token = nextToken()
      }
      return token
    },
  })
  const sdk: FirebaseAuthLike = {
    currentUser: null,
    authStateReady() {
      restore ??= new Promise<void>(resolve =>
        setTimeout(() => {
          if (stored) sdk.currentUser = user()
          resolve()
        }, 10),
      )
      return restore
    },
    onIdTokenChanged(fn) {
      listeners.add(fn)
      return () => listeners.delete(fn)
    },
    async signOut() {
      sdk.currentUser = null
      for (const l of [...listeners]) l()
    },
  }
  return {
    sdk,
    signInStarts: [],
    async signInAtProvider() {
      sdk.currentUser = user()
      for (const l of [...listeners]) l()
    },
    expire: () => (expired = true),
  }
}

export function fakeWorkOS(): FakeProvider<WorkOSClientLike> {
  type User = ReturnType<WorkOSClientLike['getUser']>
  let user: User = null
  let token = nextToken()
  let expired = false
  const signInStarts: unknown[] = []
  const sdk: WorkOSClientLike = {
    getUser: () => user,
    async getAccessToken(options) {
      if (!user) throw new Error('LoginRequiredError')
      if (expired || options?.forceRefresh) {
        expired = false
        token = nextToken()
      }
      return token
    },
    async signIn(options) {
      signInStarts.push(options?.state)
    },
    signOut() {
      user = null
    },
  }
  return {
    sdk,
    signInStarts,
    async signInAtProvider() {
      user = {
        id: 'user_01',
        email: 'joe@example.com',
        firstName: 'Joe',
        lastName: 'Gaudet',
        profilePictureUrl: null,
      }
    },
    expire: () => (expired = true),
  }
}

export function fakeSimpleAuth(): FakeProvider<SimpleAuthSessionLike> {
  const events = new Map<string, Set<Listener>>()
  const emit = (name: string) => {
    for (const l of [...(events.get(name) ?? [])]) l()
  }
  const sdk: SimpleAuthSessionLike = {
    isAuthenticated: false,
    data: { authenticated: {} },
    on(name, fn) {
      if (!events.has(name)) events.set(name, new Set())
      events.get(name)?.add(fn)
    },
    off(name, fn) {
      events.get(name)?.delete(fn)
    },
    async invalidate() {
      sdk.isAuthenticated = false
      sdk.data = { authenticated: {} }
      emit('invalidationSucceeded')
    },
  }
  return {
    sdk,
    signInStarts: [],
    async signInAtProvider() {
      sdk.isAuthenticated = true
      sdk.data = {
        authenticated: { access_token: nextToken(), sub: 'esa-joe', name: 'Joe Gaudet' },
      }
      emit('authenticationSucceeded')
    },
    expire() {},
  }
}

export interface FakeHost {
  fetch: typeof fetch
  requests: { method: string; path: string; headers: Headers; body: string }[]
  signedIn: boolean
  passkeys: { id: string; name: string; createdAt: string; lastUsedAt: string | null }[]
  /** The answer of the next password sign-in: 'ok', 'invalid' or 'limited'. */
  nextLogin: 'ok' | 'invalid' | 'limited'
  /** The answer of the next sign-out: 'ok', or 'forbidden' (a 403). */
  nextLogout: 'ok' | 'forbidden'
}

/** A host that obeys the cookie contract, in memory. Paths are under `/studio`. */
export function fakeHost(): FakeHost {
  const host: FakeHost = {
    requests: [],
    signedIn: false,
    passkeys: [],
    nextLogin: 'ok',
    nextLogout: 'ok',
    async fetch(input, init = {}) {
      const url = new URL(String(input), 'https://app.example')
      const method = (init.method ?? 'GET').toUpperCase()
      const body = typeof init.body === 'string' ? init.body : String(init.body ?? '')
      host.requests.push({ method, path: url.pathname, headers: new Headers(init.headers), body })
      const json = (status: number, data: unknown, headers: Record<string, string> = {}) =>
        new Response(JSON.stringify(data), {
          status,
          headers: { 'content-type': 'application/json', ...headers },
        })
      const empty = (status: number, headers: Record<string, string> = {}) =>
        new Response(null, { status, headers })
      switch (`${method} ${url.pathname}`) {
        case 'GET /studio/me':
          return host.signedIn
            ? json(200, { id: 'joe', name: 'Joe Gaudet', method: 'password' })
            : empty(401)
        case 'POST /studio/login':
          if (host.nextLogin === 'limited') return empty(429, { 'retry-after': '900' })
          if (host.nextLogin === 'invalid') return empty(401)
          host.signedIn = true
          return empty(204)
        case 'POST /studio/logout':
          if (host.nextLogout === 'forbidden') return empty(403)
          host.signedIn = false
          return empty(204)
        case 'POST /studio/passkeys/options':
          return json(200, { challenge: 'abc', rpId: 'app.example' })
        case 'POST /studio/passkeys/verify': {
          const { kind } = JSON.parse(body) as { kind: string }
          if (kind === 'sign-in') {
            host.signedIn = true
            return empty(204)
          }
          const row = {
            id: `pk${host.passkeys.length + 1}`,
            name: 'iCloud Keychain',
            createdAt: '2026-12-08',
            lastUsedAt: null,
          }
          host.passkeys.push(row)
          return json(201, row)
        }
        case 'GET /studio/passkeys':
          return host.signedIn ? json(200, host.passkeys) : empty(401)
        default:
          if (method === 'DELETE' && url.pathname.startsWith('/studio/passkeys/')) {
            const id = url.pathname.split('/').pop()
            host.passkeys = host.passkeys.filter(p => p.id !== id)
            return empty(204)
          }
          return empty(404)
      }
    },
  }
  return host
}
