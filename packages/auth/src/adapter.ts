import { isString, isUndefined } from '@sindresorhus/is'

/**
 * The contract that each provider adapter obeys. The session service, `authFetch` and the
 * components know only this contract, so an app changes its provider by a change of one import.
 *
 * Each adapter is also a Benchdog `SessionBridge` (`token`, `subscribe`, `signIn`, `signOut`),
 * so it plugs into `authz.connect` of `@benchdog-ts/ember` with no glue.
 */

/** The signed-in user, as each provider gives it. */
export interface AuthUser {
  /** The stable id of the user at the provider (`sub`, `uid`, `id`). */
  id: string
  /** The name to show. The email, or the id, when the provider has no name. */
  name: string
  email?: string
  /** The URL of a picture of the user. */
  picture?: string
  /** How the user signed in: `password`, `passkey` or `redirect`, when the adapter knows. */
  method?: string
}

/**
 * The session state. `unknown` is the state on the server and before the first check in the
 * browser: show no "Sign in" and do not redirect on it.
 */
export type SessionState =
  { status: 'unknown' } | { status: 'signed-out' } | { status: 'signed-in'; user: AuthUser }

/** `bearer`: each API call sends a token. `cookie`: the host keeps an `HttpOnly` cookie. */
export type Transport = 'bearer' | 'cookie'

export interface SignInOptions {
  /** The local path to go to after the sign-in. Any other value becomes `/`. */
  returnTo?: string
}

export interface AuthAdapter {
  readonly transport: Transport
  /** The name of the provider, for the sign-in button ("Continue with Auth0"). */
  readonly provider: string
  /** Asks the provider (or the host) for the current state. */
  state(): Promise<SessionState>
  /** The bearer token for the API, or null. Always null for the `cookie` transport. */
  token(): Promise<string | null>
  /** Calls `listener` when the session changes. Returns the function that stops it. */
  subscribe(listener: () => void): () => void
  /** Starts the sign-in flow of the provider. */
  signIn(options?: SignInOptions): Promise<void>
  signOut(): Promise<void>
  /**
   * Gets a new token after a 401. Returns false when it cannot, so the caller signs in again.
   * An adapter without it cannot renew.
   */
  renew?(): Promise<boolean>
  /** Completes a redirect sign-in at the callback URL, and gives the return path. */
  handleCallback?(url: URL): Promise<{ returnTo: string }>
}

export type AuthErrorCode = 'invalid' | 'rate-limited' | 'cancelled' | 'provider' | 'network'

/** A sign-in that did not complete. The components show a message for each code. */
export class AuthError extends Error {
  readonly code: AuthErrorCode
  /** Seconds to wait, for `rate-limited`, from the host's `Retry-After`. */
  readonly retryAfter: number | undefined
  /** The error of the provider (`access_denied`), for `provider`. */
  readonly providerCode: string | undefined

  constructor(
    code: AuthErrorCode,
    message: string,
    options: { retryAfter?: number; providerCode?: string } = {},
  ) {
    super(message)
    this.name = 'AuthError'
    this.code = code
    this.retryAfter = options.retryAfter
    this.providerCode = options.providerCode
  }
}

/**
 * A return path that is safe to go to: a local path that starts with one `/`. Any other value
 * (another origin, `//host`, `/\host`, a `javascript:` URL) becomes `/`, so a sign-in link
 * cannot send the user to another site.
 */
export function safeReturnTo(value: unknown): string {
  if (!isString(value)) return '/'
  let path = value.trim()
  try {
    path = decodeURIComponent(path)
  } catch {
    return '/'
  }
  const raw = value.trim()
  if (!raw.startsWith('/') || !path.startsWith('/') || path.startsWith('//')) return '/'
  if (path.includes('\\')) return '/'
  // A control character (a tab or a new line can hide a second slash) is not a plain path.
  for (const char of path) if (char.charCodeAt(0) < 0x20) return '/'
  // Give back what a URL parser reads, so a later decode cannot change the origin.
  const url = new URL(raw, 'http://local.invalid')
  if (url.origin !== 'http://local.invalid') return '/'
  return url.pathname + url.search + url.hash
}

/** True when there is no browser: a server render, where adapters must do nothing. */
export function isServer(): boolean {
  return isUndefined(globalThis.window) || isUndefined(globalThis.document)
}
