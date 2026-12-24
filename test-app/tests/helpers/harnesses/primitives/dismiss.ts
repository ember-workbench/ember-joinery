import { triggerEvent } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'
import { FxLayeredPopoverHarness } from 'test-app/tests/fixtures/primitives/layered-popover'

/** The page around the layers. */
export class Page extends Harness {
  /** A finger goes down on the page, as at the start of a scroll. */
  async touchDown(): Promise<void> {
    await triggerEvent(document.body, 'pointerdown', { pointerType: 'touch' })
  }
}

/** The outer of two nested popovers. */
export class Outer extends FxLayeredPopoverHarness {
  static override named = 'outer'
}

/** The inner of two nested popovers. */
export class Inner extends FxLayeredPopoverHarness {
  static override named = 'inner'
}
