import { CommandDialogHarness, CommandHarness } from '@ember-joinery/test-support'

/** A command, with the parts that the command harness does not name. */
export class CommandParts extends CommandHarness {
  /** The box around the search input. */
  get inputWrapper(): HTMLElement {
    return this.input.closest<HTMLElement>('[data-slot="command-input-wrapper"]')!
  }

  /** The input group that holds the search input and its icon. */
  get inputGroup(): HTMLElement {
    return this.input.parentElement!
  }

  /** The addon that holds the search icon. */
  get addon(): HTMLElement {
    return this.inputGroup.querySelector<HTMLElement>('[data-slot="input-group-addon"]')!
  }

  /** The search icon. */
  get addonIcon(): SVGElement {
    return this.addon.querySelector('svg')!
  }

  /** The heading of a group. */
  headingOf(group: Element): HTMLElement {
    return group.querySelector<HTMLElement>('[cmdk-group-heading]')!
  }

  /** The first icon of the item with this value. */
  iconOf(value: string): SVGElement {
    return this.item(value).querySelector('svg')!
  }

  /** The check at the end of the item with this value. */
  indicatorOf(value: string): Element {
    return this.item(value).querySelector('.jn-command-item-indicator')!
  }

  /** The check icon at the end of an item, or `null`. */
  checkOf(item: Element): Element | null {
    return item.querySelector('svg.jn-command-item-indicator')
  }

  /** The shortcut of the item with this value. */
  shortcutOf(value: string): HTMLElement {
    return this.item(value).querySelector<HTMLElement>('[data-slot="command-shortcut"]')!
  }

  /** The circle that the check of the item with this value draws, or `null`. */
  checkCircleOf(value: string): Element | null {
    return this.indicatorOf(value).querySelector('circle')
  }

  /** The text of an item, in its `<span>`. */
  labelOf(item: Element): HTMLElement {
    return item.querySelector('span')!
  }
}

/** A command dialog, with its hidden header. */
export class PaletteHarness extends CommandDialogHarness {
  /** The dialog's header, which only a screen reader shows. */
  get header(): HTMLElement {
    return this.content!.querySelector<HTMLElement>('[data-slot="dialog-header"]')!
  }
}
