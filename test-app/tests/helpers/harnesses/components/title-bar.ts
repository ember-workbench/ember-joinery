import { ButtonHarness, TitleBarHarness } from '@ember-joinery/test-support'

/** A title bar: a page object, with the button in its leading part and its mock controls. */
export class TitleBarPage extends TitleBarHarness {
  /** The button in the leading part. */
  get leadingButton(): ButtonHarness {
    return new ButtonHarness({ within: this.leading! })
  }

  /** The circles of the mock window controls: close, minimize and zoom. */
  get lights(): Element[] {
    return [...this.trafficLights!.children]
  }
}
