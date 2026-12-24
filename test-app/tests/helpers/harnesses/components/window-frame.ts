import { WindowFrameHarness } from '@ember-joinery/test-support'

/** A frame: a page object, with the elements that the tests put in it. */
export class Frame extends WindowFrameHarness {
  /** The first link in the sidebar. */
  get sidebarLink(): HTMLAnchorElement | null {
    return this.sidebar.querySelector('a')
  }

  /** The reference paragraph in the body, which has the muted colour. */
  get reference(): HTMLElement {
    return this.body.querySelector('#reference')!
  }

  /** The element in the body that has the inner radius. */
  get inner(): HTMLElement {
    return this.body.querySelector('#inner')!
  }
}
