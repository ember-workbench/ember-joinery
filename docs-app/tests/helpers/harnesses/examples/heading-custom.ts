import { Harness } from '@ember-joinery/test-support'

/** The example, in a root of the test's own: its headings, as the page's outline has them. */
export class OutlineHarness extends Harness {
  static override component = 'outline'

  /** Each heading inside, in order: its level (`<h2>` is 2) and its text. */
  get headings(): { level: number; text: string }[] {
    return [...this.element.querySelectorAll('h1, h2, h3, h4, h5, h6')].map(heading => ({
      level: Number(heading.localName.slice(1)),
      text: heading.textContent!.trim(),
    }))
  }
}
