import { Harness } from '@ember-joinery/test-support'

/** The link-demo example on its guide page. */
export class LinkDemo extends Harness {
  override get element(): HTMLElement {
    return document.querySelector<HTMLElement>('[data-test-example="link-demo"]')!
  }

  /** Whether the example's links are on the page. */
  get hasLinks(): boolean {
    return document.querySelector('[data-test-example="link-demo"] [data-test-jn="link"]') !== null
  }
}
