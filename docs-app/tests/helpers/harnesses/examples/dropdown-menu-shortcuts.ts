import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The menu, with the shortcut element of each item. */
export class ShortcutMenu extends DropdownMenuHarness {
  shortcutOf(label: string): HTMLElement {
    return this.item(label).querySelector<HTMLElement>('[data-slot$="shortcut"]')!
  }
}
