import { Harness } from '@ember-joinery/test-support'

export class DecisionsHarness extends Harness {
  static component = 'link-decisions'

  decision(label: string) {
    return this.part('link', label).querySelector('[data-test-jn-part="decision"]')!.textContent
  }
}
