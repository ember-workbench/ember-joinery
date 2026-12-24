import { DrawerHarness } from '@ember-joinery/test-support'

/** A drawer, with the header and the footer that its content holds. */
export class SlottedDrawerHarness extends DrawerHarness {
  /** The `drawer-header` slot in its content, or `null`. */
  get header(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('[data-slot="drawer-header"]') ?? null
  }

  /** The `drawer-footer` slot in its content, or `null`. */
  get footer(): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>('[data-slot="drawer-footer"]') ?? null
  }
}
