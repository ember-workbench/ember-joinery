import {
  AuthError,
  safeReturnTo,
  type AuthAdapter,
  type AuthUser,
  type SessionState,
} from './adapter.ts'
import { REQUESTED_WITH } from './auth-fetch.ts'
import { Listeners, goToSignIn, str } from './-private/listeners.ts'

/** The browser half of WebAuthn: `@simplewebauthn/browser`, or a module with its shape. */
export interface WebAuthnLike {
  startAuthentication(options: {
    optionsJSON: never
    useBrowserAutofill?: boolean
  }): Promise<unknown>
  startRegistration(options: { optionsJSON: never }): Promise<unknown>
}

export interface Passkey {
  id: string
  name: string
  createdAt: string
  lastUsedAt: string | null
}

export interface CookieAdapterOptions {
  /** `GET` gives the user (200) or 401. */
  me: string
  /** `POST` signs in with `username`, `password` and `next`. Also the sign-in page. */
  signIn: string
  /** `POST` signs out. */
  signOut: string
  /**
   * Turns on passkeys. `base` is the path of the passkey endpoints. `webauthn` loads the
   * browser half, so it is in your bundle only when it is used:
   * `webauthn: () => import('@simplewebauthn/browser')`.
   */
  passkeys?: { base: string; webauthn: () => Promise<WebAuthnLike> }
  /** The `fetch` to use. Default: the global `fetch`. */
  fetch?: typeof fetch
}

export interface CookieAdapter extends AuthAdapter {
  readonly transport: 'cookie'
  /** True when the adapter has passkeys. */
  readonly passkeys: boolean
  signInWithPassword(username: string, password: string, returnTo?: string): Promise<void>
  signInWithPasskey(options?: { autofill?: boolean }): Promise<void>
  addPasskey(name?: string): Promise<Passkey>
  listPasskeys(): Promise<Passkey[]>
  removePasskey(id: string): Promise<void>
}

const cancelled = (error: unknown) => {
  const e = error as { name?: string; code?: string }
  return (
    e.name === 'NotAllowedError' || e.name === 'AbortError' || e.code === 'ERROR_CEREMONY_ABORTED'
  )
}

/**
 * The adapter for a session that the host keeps in an `HttpOnly` cookie: Rails, Django,
 * Auth.js, Better Auth, or a password and passkey sign-in of your own. JavaScript never sees
 * a token, so `token()` is always null. The host contract is on the guide page "Cookie
 * sessions".
 */
export function cookieAdapter(options: CookieAdapterOptions): CookieAdapter {
  const listeners = new Listeners()
  const request = async (method: string, path: string, body?: unknown, form = false) => {
    const fetchFn = options.fetch ?? globalThis.fetch.bind(globalThis)
    const headers: Record<string, string> = { 'x-requested-with': REQUESTED_WITH }
    let payload: string | undefined
    if (body !== undefined) {
      headers['content-type'] = form ? 'application/x-www-form-urlencoded' : 'application/json'
      payload = form
        ? new URLSearchParams(body as Record<string, string>).toString()
        : JSON.stringify(body)
    }
    try {
      // A redirect could send the password to another origin: the contract answers 2xx.
      return await fetchFn(path, {
        method,
        headers,
        body: payload,
        credentials: 'same-origin',
        redirect: 'error',
      })
    } catch (e) {
      throw new AuthError('network', (e as Error).message)
    }
  }
  const fail = (response: Response): never => {
    if (response.status === 401 || response.status === 403) {
      throw new AuthError('invalid', 'The user name or password is not correct.')
    }
    if (response.status === 429) {
      const seconds = Number(response.headers.get('retry-after'))
      throw new AuthError('rate-limited', 'Too many tries.', {
        retryAfter: Number.isFinite(seconds) && seconds > 0 ? seconds : undefined,
      })
    }
    throw new AuthError('network', `The server answered ${response.status}.`)
  }
  const webauthn = async () => {
    if (!options.passkeys) throw new Error('cookieAdapter: passkeys are not turned on')
    return { base: options.passkeys.base, lib: await options.passkeys.webauthn() }
  }
  const challenge = async (base: string, kind: 'sign-in' | 'add') => {
    const response = await request('POST', `${base}/options`, { kind })
    if (!response.ok) fail(response)
    return (await response.json()) as never
  }

  return {
    transport: 'cookie',
    provider: 'this site',
    passkeys: options.passkeys !== undefined,
    async state(): Promise<SessionState> {
      const response = await request('GET', options.me)
      if (response.status === 401 || response.status === 403) return { status: 'signed-out' }
      if (!response.ok) fail(response)
      const u = (await response.json()) as Record<string, unknown>
      const id = str(u.id) ?? ''
      const user: AuthUser = {
        id,
        name: str(u.name) ?? str(u.email) ?? id,
        email: str(u.email),
        picture: str(u.picture),
        method: str(u.method),
      }
      return { status: 'signed-in', user }
    },
    token: async () => null,
    subscribe: listener => listeners.add(listener),
    async signIn(opts = {}) {
      goToSignIn(options.signIn, safeReturnTo(opts.returnTo))
    },
    async signOut() {
      const response = await request('POST', options.signOut)
      // A refused sign-out keeps the session on the server, so the UI must not say signed out.
      if (!response.ok) fail(response)
      listeners.emit()
    },
    async signInWithPassword(username, password, returnTo) {
      const body = { username, password, next: safeReturnTo(returnTo) }
      const response = await request('POST', options.signIn, body, true)
      if (!response.ok) fail(response)
      listeners.emit()
    },
    async signInWithPasskey(opts = {}) {
      const { base, lib } = await webauthn()
      const optionsJSON = await challenge(base, 'sign-in')
      let answer: unknown
      try {
        answer = await lib.startAuthentication({ optionsJSON, useBrowserAutofill: opts.autofill })
      } catch (e) {
        if (cancelled(e)) throw new AuthError('cancelled', 'No passkey was used.')
        throw new AuthError('provider', (e as Error).message)
      }
      const response = await request('POST', `${base}/verify`, {
        kind: 'sign-in',
        response: answer,
      })
      if (!response.ok) fail(response)
      listeners.emit()
    },
    async addPasskey(name) {
      const { base, lib } = await webauthn()
      const optionsJSON = await challenge(base, 'add')
      let answer: unknown
      try {
        answer = await lib.startRegistration({ optionsJSON })
      } catch (e) {
        if (cancelled(e)) throw new AuthError('cancelled', 'No passkey was added.')
        throw new AuthError('provider', (e as Error).message)
      }
      const response = await request('POST', `${base}/verify`, {
        kind: 'add',
        response: answer,
        name,
      })
      if (!response.ok) fail(response)
      return (await response.json()) as Passkey
    },
    async listPasskeys() {
      const { base } = await webauthn()
      const response = await request('GET', base)
      if (!response.ok) fail(response)
      return (await response.json()) as Passkey[]
    },
    async removePasskey(id) {
      const { base } = await webauthn()
      const response = await request('DELETE', `${base}/${encodeURIComponent(id)}`)
      if (!response.ok) fail(response)
    },
  }
}
