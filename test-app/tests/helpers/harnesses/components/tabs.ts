import { TabsHarness } from '@ember-joinery/test-support'

/** The tabs harness, with the trigger icons that these tests read. */
export class TabsView extends TabsHarness {
  /** The icon in the trigger of `value`. */
  iconIn(value: string): SVGElement | null {
    return this.trigger(value).querySelector('svg')
  }
}
