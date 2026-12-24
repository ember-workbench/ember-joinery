import { RootHarness } from 'test-app/tests/helpers/fixture'

/** The document's `<head>`, and the test root, where `InHead` renders nothing. */
export class HeadHarness extends RootHarness {
  /** The `<meta name="test-in-head">` in `<head>`, or `null`. */
  get meta(): HTMLMetaElement | null {
    return document.head.querySelector('meta[name="test-in-head"]')
  }

  /** The last element in `<head>` now. */
  get lastInHead(): Element | null {
    return document.head.lastElementChild
  }

  /** How many `<meta>` elements are in the test root. */
  get renderedMetas(): number {
    return this.element.querySelectorAll('meta').length
  }
}
