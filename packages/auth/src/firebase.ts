import { safeReturnTo, type AuthAdapter, type SessionState } from './adapter.ts'
import { goToSignIn, str } from './-private/listeners.ts'

/** The part of a Firebase `Auth` (web SDK) that the adapter calls. */
export interface FirebaseAuthLike {
  currentUser: {
    uid: string
    displayName: string | null
    email: string | null
    photoURL: string | null
    getIdToken(forceRefresh?: boolean): Promise<string>
  } | null
  /** Settles when Firebase has read the stored user. Firebase JS SDK 10.1 or later. */
  authStateReady(): Promise<void>
  onIdTokenChanged(listener: () => void): () => void
  signOut(): Promise<void>
}

/**
 * The adapter for Firebase Authentication. Pass `getAuth(app)`. `signIn` goes to the
 * sign-in page of your app (`signInPage`, default `/login`). The server checks the ID token
 * with `@benchdog-ts/identity-firebase`.
 */
export function firebaseAdapter(
  auth: FirebaseAuthLike,
  options: { signInPage?: string } = {},
): AuthAdapter {
  return {
    transport: 'bearer',
    provider: 'Firebase',
    async state(): Promise<SessionState> {
      // `currentUser` is null until Firebase reads the stored user.
      await auth.authStateReady()
      const u = auth.currentUser
      if (!u) return { status: 'signed-out' }
      return {
        status: 'signed-in',
        user: {
          id: u.uid,
          name: str(u.displayName) ?? str(u.email) ?? u.uid,
          email: str(u.email),
          picture: str(u.photoURL),
        },
      }
    },
    async token() {
      await auth.authStateReady()
      return (await auth.currentUser?.getIdToken()) ?? null
    },
    subscribe: listener => auth.onIdTokenChanged(listener),
    async signIn(opts = {}) {
      goToSignIn(options.signInPage ?? '/login', safeReturnTo(opts.returnTo))
    },
    signOut: () => auth.signOut(),
    async renew() {
      try {
        return Boolean(await auth.currentUser?.getIdToken(true))
      } catch {
        return false
      }
    },
  }
}
