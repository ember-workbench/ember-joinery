import { AuthError, safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { Listeners, str } from './-private/listeners.ts'

/** The part of an `Auth0Client` of `@auth0/auth0-spa-js` that the adapter calls. */
export interface Auth0ClientLike {
  isAuthenticated(): Promise<boolean>
  getUser(): Promise<Record<string, unknown> | undefined>
  getTokenSilently(options?: { cacheMode?: 'on' | 'off' | 'cache-only' }): Promise<string>
  loginWithRedirect(options?: { appState?: unknown }): Promise<void>
  handleRedirectCallback(url?: string): Promise<{ appState?: unknown }>
  logout(options?: unknown): Promise<void> | void
}

/**
 * The adapter for `@auth0/auth0-spa-js`. Make the client in your app, then pass it:
 *
 *   auth0Adapter(await createAuth0Client({ domain, clientId, authorizationParams }))
 *
 * The callback route calls `handleCallback`, so the app needs no `changed()` call. The server
 * checks the token with `@benchdog-ts/identity-auth0`.
 */
export function auth0Adapter(client: Auth0ClientLike): AuthAdapter {
  const listeners = new Listeners()
  const token = async () => {
    if (!(await client.isAuthenticated())) return null
    try {
      return await client.getTokenSilently()
    } catch {
      return null
    }
  }
  return {
    transport: 'bearer',
    provider: 'Auth0',
    async state(): Promise<SessionState> {
      if (!(await client.isAuthenticated())) return { status: 'signed-out' }
      const u = (await client.getUser()) ?? {}
      const id = str(u.sub) ?? ''
      return {
        status: 'signed-in',
        user: {
          id,
          name: str(u.name) ?? str(u.email) ?? id,
          email: str(u.email),
          picture: str(u.picture),
          method: 'redirect',
        },
      }
    },
    token,
    subscribe: listener => listeners.add(listener),
    async signIn(options = {}) {
      await client.loginWithRedirect({ appState: { returnTo: safeReturnTo(options.returnTo) } })
    },
    async signOut() {
      await client.logout({ logoutParams: { returnTo: location.origin } })
      listeners.emit()
    },
    async renew() {
      try {
        await client.getTokenSilently({ cacheMode: 'off' })
        return true
      } catch {
        return false
      }
    },
    async handleCallback(url) {
      try {
        const { appState } = await client.handleRedirectCallback(url.href)
        listeners.emit()
        return {
          returnTo: safeReturnTo((appState as { returnTo?: unknown } | undefined)?.returnTo),
        }
      } catch (error) {
        const e = error as { error?: string; error_description?: string; message?: string }
        throw new AuthError('provider', e.error_description ?? e.message ?? 'Sign-in failed', {
          providerCode: e.error,
        })
      }
    },
  }
}
