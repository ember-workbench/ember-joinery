import { Harness } from '@ember-joinery/test-support'

/** A test's own panel component, which owns the parts inside a Scroller. */
export class PanelHarness extends Harness {
  static override component = 'panel'
}
