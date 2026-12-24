import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

const text = (element: Element | null | undefined): string =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** An element of this component, also inside a nested Joinery component (a Button, a Card). */
function own<E extends Element = HTMLElement>(root: Element, part: string): E | null {
  return root.querySelector<E>(`[data-test-jn-part="${part}"]`)
}

function required(root: Element, part: string): HTMLElement {
  const element = own(root, part)
  if (!element) throw new Error(`Joinery auth harness: no "${part}" part`)
  return element
}

/**
 * Drives a `<PasskeyList>` from `@ember-joinery/auth`:
 *
 *   const list = new PasskeyListHarness()
 *   await list.add()
 *   assert.deepEqual(list.names, ['1Password', 'iCloud Keychain'])
 */
export class PasskeyListHarness extends Harness {
  static override component = 'passkey-list'

  /** The row of each passkey. */
  get rows(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-test-jn-part="passkey"]')]
  }

  /** The name of each passkey, in order. */
  get names(): string[] {
    return this.rows.map(row =>
      text(row.querySelector('[data-slot="item-title"]')).replace(/\s*New$/, ''),
    )
  }

  /** The names of the passkeys with the "New" badge. */
  get newNames(): string[] {
    return this.rows
      .filter(row => row.querySelector('[data-slot="badge"]'))
      .map(row => text(row.querySelector('[data-slot="item-title"]')).replace(/\s*New$/, ''))
  }

  /** Whether the "You have no passkey" note shows. */
  get isEmpty(): boolean {
    return own(this.element, 'empty') !== null
  }

  /** Whether the error alert shows. */
  get hasError(): boolean {
    return own(this.element, 'passkey-error') !== null
  }

  /** Whether the "No passkey was added" alert shows. */
  get wasCancelled(): boolean {
    return own(this.element, 'cancelled') !== null
  }

  /** Clicks "Add a passkey" and waits. */
  async add(): Promise<void> {
    await click(required(this.element, 'add'))
  }

  /** Clicks Remove on the passkey named `name`. */
  async remove(name: string): Promise<void> {
    const row = this.rows.find(r =>
      text(r.querySelector('[data-slot="item-title"]')).startsWith(name),
    )
    if (!row) throw new Error(`PasskeyListHarness: no passkey named ${name}`)
    await click(row.querySelector('button') as HTMLButtonElement)
  }
}
