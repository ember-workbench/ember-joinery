import { Harness, child } from '@ember-joinery/test-support'
import {
  FxDisclosureHarness,
  FxToggleHarness,
  FxToolbarHarness,
} from 'test-app/tests/fixtures/harness/harnesses'

/** A page object, with the legacy decorators the test app compiles with. */
export class FormatBar extends FxToolbarHarness {
  static override named = 'format'

  @child(FxToggleHarness, 'bold') declare bold: FxToggleHarness
  @child(FxToggleHarness, { index: 1 }) declare second: FxToggleHarness
  @child(FxDisclosureHarness) declare more: FxDisclosureHarness
}

/** A toggle harness whose default name is `italic`. */
export class ItalicHarness extends FxToggleHarness {
  static override named = 'italic'
}

/** A harness that drives a toggle or a disclosure. */
export class ControlHarness extends Harness {
  static override component = ['fx-toggle', 'fx-disclosure']
}

/** The disclosure named `more`, whose content goes into the top layer. */
export class TopLayerMenu extends FxDisclosureHarness {
  static override named = 'more'
  @child(FxToggleHarness, 'wrap') declare wrap: FxToggleHarness

  /** Whether the content is in the top layer, an open popover. */
  get isContentShown(): boolean {
    return this.content.matches(':popover-open')
  }
}

/** The disclosure named `more`, whose content goes through a portal. */
export class PortalMenu extends FxDisclosureHarness {
  static override named = 'more'
  @child(FxToggleHarness, 'wrap') declare wrap: FxToggleHarness
  @child(FxDisclosureHarness, 'nested') declare nested: FxDisclosureHarness

  /** The first button in the nested disclosure's content. */
  get deepButton(): HTMLButtonElement | null {
    return this.nested.content.getElementsByTagName('button')[0] ?? null
  }
}
