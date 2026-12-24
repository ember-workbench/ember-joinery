import { DEMO_USER, memoryAdapter, session, type MemoryAdapter } from '@ember-joinery/auth'

// The guide has no sign-in server, so its examples use the in-memory adapter. In your app,
// configure a real adapter once, in the application route: see "Adapters".
const adapters = new WeakMap<object, Record<string, MemoryAdapter>>()

/**
 * The demo adapter of `kind` for this app: `cookie` (a password and passkeys) or `redirect`
 * (Auth0). It makes the session use it, and keeps one of each for each app.
 */
export function useDemoAdapter(context: object, kind: 'cookie' | 'redirect'): MemoryAdapter {
  const s = session(context)
  const own = adapters.get(s) ?? {}
  adapters.set(s, own)
  const adapter = (own[kind] ??=
    kind === 'cookie' ? memoryAdapter() : memoryAdapter({ transport: 'bearer', provider: 'Auth0' }))
  if (s.adapter !== adapter) s.configure(adapter)
  return adapter
}

export { DEMO_USER }
