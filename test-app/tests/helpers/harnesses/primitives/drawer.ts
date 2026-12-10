import { DrawerHarness } from '@ember-joinery/test-support'

/** A drawer, with the hit area that vaul puts in its handle. */
export class HandleDrawerHarness extends DrawerHarness {
  /** The hit area (`data-vaul-handle-hitarea`) in its handle, or `null`. */
  get hitArea(): HTMLElement | null {
    return this.handle?.querySelector<HTMLElement>('[data-vaul-handle-hitarea]') ?? null
  }
}
