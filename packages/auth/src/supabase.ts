import { safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { goToSignIn, str } from './-private/listeners.ts'

interface SupabaseSession {
  access_token: string
  user: { id: string; email?: string; user_metadata?: Record<string, unknown> }
}

/** The part of a `SupabaseClient` of `@supabase/supabase-js` that the adapter calls. */
export interface SupabaseLike {
  auth: {
    getSession(): Promise<{ data: { session: SupabaseSession | null } }>
    refreshSession(): Promise<{ data: { session: SupabaseSession | null }; error: unknown }>
    onAuthStateChange(callback: (event: string) => void): {
      data: { subscription: { unsubscribe(): void } }
    }
    signOut(): Promise<{ error: unknown }>
  }
}

/**
 * The adapter for `@supabase/supabase-js`. Supabase has many sign-in methods, so `signIn`
 * goes to the sign-in page of your app (`signInPage`, default `/login`). The server checks
 * the token with `@benchdog-ts/identity-supabase`.
 */
export function supabaseAdapter(
  client: SupabaseLike,
  options: { signInPage?: string } = {},
): AuthAdapter {
  return {
    transport: 'bearer',
    provider: 'Supabase',
    async state(): Promise<SessionState> {
      const { session } = (await client.auth.getSession()).data
      if (!session) return { status: 'signed-out' }
      const u = session.user
      const meta = u.user_metadata ?? {}
      return {
        status: 'signed-in',
        user: {
          id: u.id,
          name: str(meta.full_name) ?? str(meta.name) ?? u.email ?? u.id,
          email: u.email,
          picture: str(meta.avatar_url),
        },
      }
    },
    async token() {
      return (await client.auth.getSession()).data.session?.access_token ?? null
    },
    subscribe(listener) {
      const { subscription } = client.auth.onAuthStateChange(() => listener()).data
      return () => subscription.unsubscribe()
    },
    async signIn(opts = {}) {
      goToSignIn(options.signInPage ?? '/login', safeReturnTo(opts.returnTo))
    },
    async signOut() {
      await client.auth.signOut()
    },
    async renew() {
      const { data, error } = await client.auth.refreshSession()
      return !error && data.session !== null
    },
  }
}
