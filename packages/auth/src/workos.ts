import { AuthError, safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { Listeners, str } from './-private/listeners.ts'

/** The part of a client of `@workos-inc/authkit-js` (`createClient`) that the adapter calls. */
export interface WorkOSClientLike {
  getUser(): {
    id: string
    email: string
    firstName: string | null
    lastName: string | null
    profilePictureUrl: string | null
  } | null
  getAccessToken(options?: { forceRefresh?: boolean }): Promise<string>
  signIn(options?: { state?: unknown }): Promise<void>
  signOut(options?: { returnTo?: string }): void
}

// The return path waits here during the redirect. It is a path, never a token.
const RETURN_KEY = 'joinery-auth:returnTo'

/**
 * The adapter for WorkOS AuthKit (`@workos-inc/authkit-js`). The client completes the
 * redirect itself in `createClient`; the callback route then calls `handleCallback`, which
 * tells the listeners and gives the return path. The server checks the token with
 * `@benchdog-ts/identity-workos`.
 */
export function workosAdapter(client: WorkOSClientLike): AuthAdapter {
  const listeners = new Listeners()
  return {
    transport: 'bearer',
    provider: 'WorkOS',
    async state(): Promise<SessionState> {
      const u = client.getUser()
      if (!u) return { status: 'signed-out' }
      const name = [u.firstName, u.lastName].filter(Boolean).join(' ')
      return {
        status: 'signed-in',
        user: {
          id: u.id,
          name: name || u.email,
          email: u.email,
          picture: str(u.profilePictureUrl),
          method: 'redirect',
        },
      }
    },
    async token() {
      if (!client.getUser()) return null
      try {
        return await client.getAccessToken()
      } catch {
        return null
      }
    },
    subscribe: listener => listeners.add(listener),
    async signIn(options = {}) {
      sessionStorage.setItem(RETURN_KEY, safeReturnTo(options.returnTo))
      await client.signIn()
    },
    async signOut() {
      client.signOut({ returnTo: location.origin })
      listeners.emit()
    },
    async renew() {
      try {
        return Boolean(await client.getAccessToken({ forceRefresh: true }))
      } catch {
        return false
      }
    },
    async handleCallback(url) {
      const error = url.searchParams.get('error')
      if (error) {
        throw new AuthError('provider', url.searchParams.get('error_description') ?? error, {
          providerCode: error,
        })
      }
      const returnTo = safeReturnTo(sessionStorage.getItem(RETURN_KEY))
      sessionStorage.removeItem(RETURN_KEY)
      listeners.emit()
      return { returnTo }
    },
  }
}
