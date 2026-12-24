import { safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { str } from './-private/listeners.ts'

/** The part of a Clerk instance of `@clerk/clerk-js` that the adapter calls. */
export interface ClerkLike {
  session:
    { getToken(options?: { skipCache?: boolean }): Promise<string | null> } | null | undefined
  user:
    | {
        id: string
        fullName?: string | null
        primaryEmailAddress?: { emailAddress: string } | null
        imageUrl?: string
      }
    | null
    | undefined
  addListener(listener: () => void): () => void
  redirectToSignIn(options?: { signInForceRedirectUrl?: string }): Promise<unknown>
  signOut(): Promise<void>
}

/**
 * The adapter for `@clerk/clerk-js`. Pass the loaded Clerk instance. The server checks the
 * token with `@benchdog-ts/identity-clerk`.
 */
export function clerkAdapter(clerk: ClerkLike): AuthAdapter {
  return {
    transport: 'bearer',
    provider: 'Clerk',
    async state(): Promise<SessionState> {
      const u = clerk.user
      if (!clerk.session || !u) return { status: 'signed-out' }
      const email = u.primaryEmailAddress?.emailAddress
      return {
        status: 'signed-in',
        user: {
          id: u.id,
          name: str(u.fullName) ?? email ?? u.id,
          email,
          picture: str(u.imageUrl),
          method: 'redirect',
        },
      }
    },
    async token() {
      return (await clerk.session?.getToken()) ?? null
    },
    subscribe: listener => clerk.addListener(listener),
    async signIn(options = {}) {
      await clerk.redirectToSignIn({ signInForceRedirectUrl: safeReturnTo(options.returnTo) })
    },
    signOut: () => clerk.signOut(),
    async renew() {
      return Boolean(await clerk.session?.getToken({ skipCache: true }))
    },
  }
}
