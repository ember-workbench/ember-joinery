import { waitForPromise } from '@ember/test-waiters'

/**
 * The devices the browser lists, of one kind or all: `settled()` waits for the list. It
 * resolves with `[]` where there is no camera API. The labels are empty until the user allows a
 * camera or a microphone.
 *
 *   const cameras = await listDevices(navigator.mediaDevices, 'videoinput')
 */
export function listDevices(
  mediaDevices: MediaDevices | undefined,
  kind?: MediaDeviceKind,
): Promise<MediaDeviceInfo[]> {
  const list = async (): Promise<MediaDeviceInfo[]> => {
    const devices = (await mediaDevices?.enumerateDevices?.()) ?? []
    return kind ? devices.filter(device => device.kind === kind) : devices
  }
  return waitForPromise(list())
}
