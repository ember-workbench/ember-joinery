import { DocumentHarness, LinkHarness } from '@ember-joinery/test-support'

/** The page, with the example's links. */
export class ExamplePage extends DocumentHarness {
  get example(): HTMLElement {
    return this.element.querySelector<HTMLElement>('[data-test-example="link-active"]')!
  }

  /** Whether the example's links are on the page. */
  get hasLinks(): boolean {
    return (
      this.element.querySelector('[data-test-example="link-active"] [data-test-jn="link"]') !== null
    )
  }

  /** The example's links, by their text. */
  get links(): Record<string, LinkHarness> {
    return Object.fromEntries(
      LinkHarness.findAll()
        .filter(link => this.example.contains(link.element))
        .map(link => [link.text, link]),
    )
  }
}
