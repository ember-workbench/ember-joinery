import { Harness } from '@ember-joinery/test-support'

/** A test panel: the component around the wrappers. */
export class PanelHarness extends Harness {
  static override component = 'panel'
}

/** A test frame: a wrapper component. */
export class FrameHarness extends Harness {
  static override component = 'frame'
}

/** A test badge: a component that is not a wrapper. */
export class BadgeHarness extends Harness {
  static override component = 'badge'
}
