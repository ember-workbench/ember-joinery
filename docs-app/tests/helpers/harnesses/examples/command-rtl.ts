import { CommandHarness } from '@ember-joinery/test-support'

/** The command, with the icon of its search field and the parts of an item. */
export class RtlCommand extends CommandHarness {
  /** The search icon, next to the input. */
  get searchIcon(): SVGElement {
    return this.input.parentElement!.querySelector('svg')!
  }

  /** The keyboard shortcut of `item`. */
  shortcutOf(item: HTMLElement): HTMLElement {
    return item.querySelector<HTMLElement>('[data-slot="command-shortcut"]')!
  }

  /** The first text span of `item`: its label. */
  labelOf(item: HTMLElement): HTMLElement {
    return item.querySelector('span')!
  }
}
