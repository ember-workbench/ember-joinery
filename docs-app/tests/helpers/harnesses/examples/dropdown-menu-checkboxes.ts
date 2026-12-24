import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The menu, with the check mark of each item. */
export class CheckboxMenu extends DropdownMenuHarness {
  checkMark(item: string): SVGElement | null {
    return this.item(item).querySelector('svg')
  }
}
