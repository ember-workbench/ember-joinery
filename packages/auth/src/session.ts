import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'
import { waitForPromise } from '@ember/test-waiters'
import type Owner from '@ember/owner'
import type RouterService from '@ember/routing/router-service'
import type Transition from '@ember/routing/transition'
import { service } from '@ember-joinery/primitives/service'
import {
  isServer,
  safeReturnTo,
  type AuthAdapter,
  type AuthUser,
  type SessionState,
} from './adapter.ts'
import { crossTab } from './cross-tab.ts'

export interface SessionOptions {
  /**
   * The route of your sign-in page (the one with `<SignInForm>`). With it, the guard goes
   * there with a `returnTo` query param. Without it, the guard calls `adapter.signIn()`,
   * which goes to the provider.
   */
  signInRoute?: string
  /** True on the server (a Veneer render). Default: true when there is no `window`. */
  server?: boolean
  /** The name of the channel for the sign-out in other tabs. */
  channel?: string
}

/**
 * The session of the app: one instance for each app instance, and so for each test. Get it
 * with `session(this)` from a component or a route. Configure it one time, in the
 * application route:
 *
 *   session(this).configure(auth0Adapter(client), { signInRoute: 'login' })
 */
export class Session {
  /** `unknown` until the first check, and always on the server. */
  @tracked state: SessionState = { status: 'unknown' }
  /** True after a sign-out in another tab of this origin, until the next sign-in. */
  @tracked signedOutElsewhere = false

  // Tracked, so the components follow a second configure().
  @tracked adapter: AuthAdapter | undefined
  @tracked options: SessionOptions = {}
  /** Settles after the first check of the state. */
  ready: Promise<void> = Promise.resolve()

  #owner: Owner
  // Counts the changes of state. A check that started before a later change is dropped.
  #version = 0
  #stops: (() => void)[] = []
  #tab: ReturnType<typeof crossTab> | undefined

  constructor(owner: Owner) {
    this.#owner = owner
    registerDestructor(this, () => this.#stop())
  }

  get user(): AuthUser | undefined {
    return this.state.status === 'signed-in' ? this.state.user : undefined
  }

  get isSignedIn(): boolean {
    return this.state.status === 'signed-in'
  }

  get isServer(): boolean {
    return this.options.server ?? isServer()
  }

  /** Uses `adapter` from now on, and checks the state (not on the server). */
  configure(adapter: AuthAdapter, options: SessionOptions = {}): this {
    this.#stop()
    this.adapter = adapter
    this.options = options
    this.state = { status: 'unknown' }
    if (this.isServer) return this
    this.#stops.push(adapter.subscribe(() => void this.refresh()))
    this.#tab = crossTab(() => {
      this.#version++
      this.signedOutElsewhere = true
      this.state = { status: 'signed-out' }
    }, options.channel)
    this.ready = this.refresh()
    return this
  }

  /** Asks the adapter for the state again. An error keeps the last state. */
  async refresh(): Promise<void> {
    const adapter = this.adapter
    if (!adapter || this.isServer) return
    const version = ++this.#version
    const next = await waitForPromise(adapter.state()).catch(() => undefined)
    if (!next || this.adapter !== adapter || version !== this.#version) return
    this.state = next
    if (next.status === 'signed-in') this.signedOutElsewhere = false
  }

  /** Goes to the sign-in route with `returnTo`, or with no such route, to the provider. */
  async signIn(returnTo?: string): Promise<void> {
    const safe = safeReturnTo(returnTo)
    if (this.options.signInRoute) {
      this.router.transitionTo(this.options.signInRoute, { queryParams: { returnTo: safe } })
      return
    }
    await this.#adapter().signIn({ returnTo: safe })
  }

  /** Signs out here and in each other tab. */
  async signOut(): Promise<void> {
    await waitForPromise(this.#adapter().signOut())
    this.#version++
    this.state = { status: 'signed-out' }
    this.#tab?.signedOut()
  }

  /** Completes a redirect sign-in at `url`, and gives the return path. */
  async handleCallback(url: URL): Promise<string> {
    const adapter = this.#adapter()
    if (!adapter.handleCallback) return '/'
    const { returnTo } = await waitForPromise(adapter.handleCallback(url))
    await this.refresh()
    return safeReturnTo(returnTo)
  }

  /** The router service of the app. */
  get router(): RouterService {
    return this.#owner.lookup('service:router') as RouterService
  }

  #adapter(): AuthAdapter {
    if (!this.adapter) throw new Error('Joinery auth: call session(this).configure(adapter) first')
    return this.adapter
  }

  #stop(): void {
    for (const stop of this.#stops.splice(0)) stop()
    this.#tab?.stop()
    this.#tab = undefined
  }
}

/** The `Session` of the app that `context` (a component, a route) belongs to. */
export function session(context: object): Session {
  return service(context, Session)
}

type RouteInfoLike = {
  name: string
  paramNames: string[]
  params: Record<string, unknown>
  queryParams: Record<string, unknown>
  parent: RouteInfoLike | null
}

/** The URL that `transition` goes to. */
function targetUrl(router: RouterService, transition: Transition): string {
  const to = transition.to as unknown as RouteInfoLike | null
  if (!to) return '/'
  const models: unknown[] = []
  for (let r: RouteInfoLike | null = to; r; r = r.parent) {
    models.unshift(...r.paramNames.map(name => r?.params[name]))
  }
  const url = router.urlFor(to.name, ...(models as string[]), { queryParams: to.queryParams })
  return withoutLocationPrefix(url, router.rootURL)
}

// urlFor adds the prefix of the location: `#` for a hash location, the rootURL for a history
// location. transitionTo() takes the path without it.
function withoutLocationPrefix(url: string, rootURL: string): string {
  const path = url.startsWith('#') ? url.slice(1) : url
  const root = rootURL.replace(/\/$/, '')
  return root && path.startsWith(`${root}/`) ? path.slice(root.length) : path
}

/**
 * Guards a route: call it in `beforeModel`. A signed-out user goes to the sign-in route with
 * `returnTo`, or to the provider. On the server it does nothing, so the server never renders
 * a wrong redirect; the browser checks after hydration.
 *
 *   beforeModel(transition: Transition) {
 *     return requireSignIn(this, transition)
 *   }
 */
export async function requireSignIn(route: object, transition: Transition): Promise<void> {
  const s = session(route)
  if (s.isServer) return
  await s.ready
  // Only a known sign-out redirects. `unknown` here means the check failed (the network, a
  // server error): the API answers 401 if the session is gone, and authFetch handles that.
  if (s.state.status !== 'signed-out') return
  transition.abort()
  await s.signIn(targetUrl(s.router, transition))
}
