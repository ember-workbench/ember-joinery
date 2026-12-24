import { isString } from '@sindresorhus/is'
import { safeReturnTo, type AuthAdapter } from './adapter.ts'

type Fetch = typeof fetch

/** The header that marks a request as from this app, for the host's same-origin check. */
export const REQUESTED_WITH = 'joinery-auth'

export interface AuthFetchOptions {
  /** The `fetch` to wrap. Default: the global `fetch`. */
  fetch?: Fetch
  /** Called after a second 401, with the URL of the request. Default: `adapter.signIn()`. */
  onUnauthorized?(url: string): Promise<void> | void
  /**
   * The other origins that get the session, such as `https://api.example.com`. The origin of
   * the app always gets it. A request to any other origin goes out as it is, with no token.
   */
  origins?: string[]
}

const urlOf = (input: RequestInfo | URL): string =>
  isString(input) ? input : input instanceof URL ? input.href : input.url

/**
 * A `fetch` that sends the session of `adapter`.
 *
 * - Bearer: it adds `Authorization: Bearer <token>`, unless the request has its own header.
 * - Cookie: it sends `credentials: 'same-origin'` and `X-Requested-With: joinery-auth`.
 * - Another origin: it sends the request as it is, unless `origins` has the origin.
 *
 * On a 401 it renews one time and sends the request again. On a second 401 it calls
 * `onUnauthorized`, or `adapter.signIn()`. It gives the response back in all cases.
 */
export function authFetch(adapter: AuthAdapter, options: AuthFetchOptions = {}): Fetch {
  const send = async (input: RequestInfo | URL, init: RequestInit): Promise<Response> => {
    const fetchFn = options.fetch ?? globalThis.fetch.bind(globalThis)
    const headers = new Headers(init.headers ?? (input instanceof Request ? input.headers : {}))
    if (adapter.transport === 'cookie') {
      if (!headers.has('x-requested-with')) headers.set('x-requested-with', REQUESTED_WITH)
      return fetchFn(input, { credentials: 'same-origin', ...init, headers })
    }
    const token = await adapter.token()
    if (token && !headers.has('authorization')) headers.set('authorization', `Bearer ${token}`)
    return fetchFn(input, { ...init, headers })
  }

  // A Request body can be read one time, so each send gets a copy.
  const copy = (input: RequestInfo | URL) => (input instanceof Request ? input.clone() : input)

  return async (input, init = {}) => {
    const origin = new URL(urlOf(input), location.href).origin
    if (origin !== location.origin && !options.origins?.includes(origin)) {
      return (options.fetch ?? globalThis.fetch.bind(globalThis))(input, init)
    }
    let response = await send(copy(input), init)
    if (response.status !== 401) return response
    if (adapter.renew && (await adapter.renew())) {
      response = await send(copy(input), init)
      if (response.status !== 401) return response
    }
    if (options.onUnauthorized) await options.onUnauthorized(urlOf(input))
    else await adapter.signIn({ returnTo: safeReturnTo(location.pathname + location.search) })
    return response
  }
}
