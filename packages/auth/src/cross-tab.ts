import { isUndefined } from '@sindresorhus/is'

/** The default name of the channel that tells the other tabs about a sign-out. */
export const AUTH_CHANNEL = 'joinery-auth'

interface ChannelLike {
  postMessage(message: unknown): void
  addEventListener(type: 'message', listener: (event: MessageEvent) => void): void
  removeEventListener(type: 'message', listener: (event: MessageEvent) => void): void
  close(): void
}

/**
 * Tells the other tabs of this origin that the user signed out, and calls `onSignedOut` when
 * another tab says so. Returns `{ signedOut, stop }`. With no `BroadcastChannel` (a server
 * render, an old browser), it does nothing.
 */
export function crossTab(
  onSignedOut: () => void,
  name = AUTH_CHANNEL,
  open: (name: string) => ChannelLike | undefined = n =>
    isUndefined(globalThis.BroadcastChannel) ? undefined : new BroadcastChannel(n),
): { signedOut(): void; stop(): void } {
  const channel = open(name)
  const listener = (event: MessageEvent) => {
    if ((event.data as { type?: unknown } | null)?.type === 'signed-out') onSignedOut()
  }
  channel?.addEventListener('message', listener)
  return {
    signedOut: () => channel?.postMessage({ type: 'signed-out' }),
    stop() {
      channel?.removeEventListener('message', listener)
      channel?.close()
    },
  }
}
