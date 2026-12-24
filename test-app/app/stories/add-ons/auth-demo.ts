import { DEMO_USER, memoryAdapter, session, type MemoryAdapter } from '@ember-joinery/auth'

// The stories have no sign-in server, so they use the in-memory adapter.
export function useStoryAdapter(
  context: object,
  options: { redirect?: boolean; signedIn?: boolean } = {},
): MemoryAdapter {
  const adapter = options.redirect
    ? memoryAdapter({ transport: 'bearer', provider: 'Auth0' })
    : memoryAdapter()
  if (options.signedIn) adapter.signInAs(DEMO_USER)
  session(context).configure(adapter)
  return adapter
}
