import { isString } from '@sindresorhus/is'

type Listener = () => void

/** A set of change listeners: `add` returns the function that removes the listener. */
export class Listeners {
  #set = new Set<Listener>()

  add(listener: Listener): () => void {
    this.#set.add(listener)
    return () => void this.#set.delete(listener)
  }

  emit(): void {
    for (const listener of [...this.#set]) listener()
  }
}

/** A string, or undefined for any other value. */
export function str(value: unknown): string | undefined {
  return isString(value) && value !== '' ? value : undefined
}

/**
 * Sends the browser to the sign-in page of the app, with the return path. The adapters with
 * no redirect flow of their own use it.
 */
export function goToSignIn(page: string, returnTo: string): void {
  const url = new URL(page, location.origin)
  url.searchParams.set('returnTo', returnTo)
  location.assign(url.pathname + url.search)
}
