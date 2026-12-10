import { Harness } from '@ember-joinery/test-support'

/** The table: each row's answers, in column order. */
export class GuardsHarness extends Harness {
  static component = 'guards'

  answers(label: string) {
    return [...this.part('row', label).querySelectorAll('td')].map(cell => cell.textContent!.trim())
  }
}
