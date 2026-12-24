import { click } from '@ember/test-helpers'
import { Harness, child } from '@ember-joinery/test-support'

/** One disclosure: its state is read from `aria-expanded`, as a screen reader reads it. */
export class DisclosureHarness extends Harness {
  static component = 'disclosure'

  get trigger() {
    return this.part('trigger')
  }

  get isOpen() {
    return this.trigger.getAttribute('aria-expanded') === 'true'
  }

  async toggle() {
    await click(this.trigger)
  }
}

/** The whole example, as a page object: two disclosures, and the parent's own controls. */
export class ExampleHarness extends Harness {
  static component = 'controllable-state-example'

  @child(DisclosureHarness, 'uncontrolled') declare uncontrolled: DisclosureHarness
  @child(DisclosureHarness, 'controlled') declare controlled: DisclosureHarness

  /** What the parent says the controlled one is: `open` or `closed`. */
  get parentState() {
    return this.part('state').textContent!.trim()
  }

  async closeFromOutside() {
    await click(this.part('close'))
  }
}
