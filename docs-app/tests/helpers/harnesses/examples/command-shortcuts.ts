import { CommandHarness } from '@ember-joinery/test-support'

/** The command menu, with the shortcut in each item. */
export class ShortcutCommand extends CommandHarness {
  shortcut(item: HTMLElement): HTMLElement | null {
    return item.querySelector('[data-slot="command-shortcut"]')
  }
}
