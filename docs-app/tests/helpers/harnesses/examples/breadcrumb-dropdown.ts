import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The menu that the Components crumb opens, with the chevron in its trigger. */
export class ComponentsMenu extends DropdownMenuHarness {
  get chevron(): SVGElement {
    return this.trigger.querySelector('svg')!
  }
}
