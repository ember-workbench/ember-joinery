import { click } from '@ember/test-helpers'
import { DropdownMenuHarness } from '@ember-joinery/test-support'

const text = (element: Element | null | undefined): string =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/**
 * Drives a `<UserMenu>` from `@ember-joinery/auth`. It is a `DropdownMenuHarness` (open,
 * items, select), named `user-menu`:
 *
 *   const menu = new UserMenuHarness()
 *   await menu.signOut()
 */
export class UserMenuHarness extends DropdownMenuHarness {
  static override named = 'user-menu'

  /** The name on the menu button. */
  get userName(): string {
    return text(this.trigger).replace(/^[A-Z]{1,2}\s/, '')
  }

  /** Opens the menu and selects Sign out. */
  async signOut(): Promise<void> {
    await this.open()
    // Sign out is always the last item, in any language.
    const item = this.itemElements.at(-1)
    if (!item) throw new Error('UserMenuHarness: the menu has no items')
    await click(item)
  }
}
