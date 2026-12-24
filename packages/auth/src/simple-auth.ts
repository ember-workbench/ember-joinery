import { safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { goToSignIn, str } from './-private/listeners.ts'

type Listener = () => void

/** The part of the `session` service of ember-simple-auth that the adapter calls. */
export interface SimpleAuthSessionLike {
  isAuthenticated: boolean
  data: { authenticated: Record<string, unknown> }
  on(event: 'authenticationSucceeded' | 'invalidationSucceeded', listener: Listener): void
  off(event: 'authenticationSucceeded' | 'invalidationSucceeded', listener: Listener): void
  invalidate(): Promise<void>
}

/**
 * The adapter for ember-simple-auth. Pass its `session` service. The token is the
 * `access_token`, `id_token` or `token` of the authenticated data. `signIn` goes to the
 * sign-in page of your app (`signInPage`, default `/login`).
 */
export function simpleAuthAdapter(
  session: SimpleAuthSessionLike,
  options: { signInPage?: string } = {},
): AuthAdapter {
  const data = () => session.data.authenticated
  return {
    transport: 'bearer',
    provider: 'ember-simple-auth',
    async state(): Promise<SessionState> {
      if (!session.isAuthenticated) return { status: 'signed-out' }
      const d = data()
      const id = str(d.sub) ?? str(d.id) ?? str(d.email) ?? 'user'
      return {
        status: 'signed-in',
        user: { id, name: str(d.name) ?? str(d.email) ?? id, email: str(d.email) },
      }
    },
    async token() {
      if (!session.isAuthenticated) return null
      const d = data()
      return str(d.access_token) ?? str(d.id_token) ?? str(d.token) ?? null
    },
    subscribe(listener) {
      session.on('authenticationSucceeded', listener)
      session.on('invalidationSucceeded', listener)
      return () => {
        session.off('authenticationSucceeded', listener)
        session.off('invalidationSucceeded', listener)
      }
    },
    async signIn(opts = {}) {
      goToSignIn(options.signInPage ?? '/login', safeReturnTo(opts.returnTo))
    },
    signOut: () => session.invalidate(),
  }
}
