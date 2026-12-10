import { PaginationHarness } from '@ember-joinery/test-support'

/** The pagination harness, with the parts and inner elements these tests read. */
export class Pages extends PaginationHarness {
  /** The content part, the list of items. */
  get content() {
    return this.part('content')
  }

  /** The first item part. */
  get item() {
    return this.part('item')
  }

  /** The ellipsis part. */
  get ellipsis() {
    return this.part('ellipsis')
  }

  /** The ellipsis's icon. */
  get ellipsisIcon() {
    return this.ellipsis.querySelector('svg')
  }

  /** The ellipsis's text for screen readers. */
  get ellipsisLabel() {
    return this.ellipsis.querySelector('[data-slot="visually-hidden"]')
  }

  /** The previous link's icon. */
  get previousIcon() {
    return this.previous.querySelector('svg')
  }

  /** The path of the previous link's icon. */
  get previousIconPath() {
    return this.previousIcon?.querySelector('path') ?? null
  }

  /** The previous link's text. */
  get previousText() {
    return this.previous.querySelector('span')
  }

  /** The next link's icon, its last child. */
  get nextIcon() {
    return this.next.lastElementChild
  }

  /** The next link's text. */
  get nextText() {
    return this.next.querySelector('span')
  }
}
