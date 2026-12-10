import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** A menu, with the addon its trigger sits in: the menu goes around it, so it is the menu's part. */
export class AddonMenu extends DropdownMenuHarness {
  get addon(): HTMLElement {
    return this.trigger.closest<HTMLElement>('[data-slot="input-group-addon"]')!
  }
}
