import { AuthError, safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { str } from './-private/listeners.ts'

type Listener = () => void

interface OidcUserLike {
  access_token: string
  expired?: boolean
  profile: Record<string, unknown>
  state?: unknown
}

/** The part of an oidc-client-ts `UserManager` that the adapter calls. */
export interface UserManagerLike {
  getUser(): Promise<OidcUserLike | null>
  signinRedirect(args?: { state?: unknown }): Promise<void>
  signinRedirectCallback(url?: string): Promise<OidcUserLike>
  signinSilent(): Promise<OidcUserLike | null>
  /** On a full-page redirect it removes the user, then never settles. */
  signoutRedirect(): Promise<void>
  events: {
    addUserLoaded(fn: Listener): unknown
    removeUserLoaded(fn: Listener): unknown
    addUserUnloaded(fn: Listener): unknown
    removeUserUnloaded(fn: Listener): unknown
  }
}

/**
 * The adapter for any OIDC issuer through `oidc-client-ts`: Okta, Keycloak, Entra ID, Cognito,
 * Zitadel, Google and others. An expired user gets one silent renew. The server checks the
 * token with `@benchdog-ts/identity-oidc`.
 */
export function oidcAdapter(
  manager: UserManagerLike,
  options: { provider?: string } = {},
): AuthAdapter {
  const renew = async () => {
    try {
      return (await manager.signinSilent()) !== null
    } catch {
      return false
    }
  }
  const current = async (): Promise<OidcUserLike | null> => {
    const user = await manager.getUser()
    if (!user) return null
    if (!user.expired) return user
    return (await renew()) ? manager.getUser() : null
  }
  return {
    transport: 'bearer',
    provider: options.provider ?? 'your identity provider',
    async state(): Promise<SessionState> {
      const user = await current()
      if (!user) return { status: 'signed-out' }
      const p = user.profile
      const id = str(p.sub) ?? ''
      return {
        status: 'signed-in',
        user: {
          id,
          name: str(p.name) ?? str(p.preferred_username) ?? str(p.email) ?? id,
          email: str(p.email),
          picture: str(p.picture),
          method: 'redirect',
        },
      }
    },
    async token() {
      return (await current())?.access_token ?? null
    },
    subscribe(listener) {
      manager.events.addUserLoaded(listener)
      manager.events.addUserUnloaded(listener)
      return () => {
        manager.events.removeUserLoaded(listener)
        manager.events.removeUserUnloaded(listener)
      }
    },
    async signIn(opts = {}) {
      await manager.signinRedirect({ state: { returnTo: safeReturnTo(opts.returnTo) } })
    },
    async signOut() {
      // signoutRedirect never settles when it leaves the page, so wait only until it removes
      // the user. An error before that comes through the race.
      const removed = new Promise<void>(resolve => {
        const done = () => {
          manager.events.removeUserUnloaded(done)
          resolve()
        }
        manager.events.addUserUnloaded(done)
      })
      await Promise.race([removed, manager.signoutRedirect()])
    },
    renew,
    async handleCallback(url) {
      const error = url.searchParams.get('error')
      if (error) {
        throw new AuthError('provider', url.searchParams.get('error_description') ?? error, {
          providerCode: error,
        })
      }
      try {
        const user = await manager.signinRedirectCallback(url.href)
        return {
          returnTo: safeReturnTo((user.state as { returnTo?: unknown } | undefined)?.returnTo),
        }
      } catch (e) {
        throw new AuthError('provider', (e as Error).message)
      }
    },
  }
}
