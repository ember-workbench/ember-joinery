import { DrawerHarness } from '@ember-joinery/test-support'

/** The drawer, with the live region that says where it rests. */
export class SnapDrawer extends DrawerHarness {
  /** The live region in the content. */
  get liveRegion(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('[aria-live]')!
  }
}
