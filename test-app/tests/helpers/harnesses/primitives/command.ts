import { click } from '@ember/test-helpers'
import { CommandHarness } from '@ember-joinery/test-support'

/** A command, with the cmdk parts that the command harness does not name. */
export class CommandParts extends CommandHarness {
  /** The sizer inside the list, or `null`. */
  get sizer(): Element | null {
    return this.list.querySelector('[cmdk-list-sizer]')
  }

  /** The heading of a group. */
  headingOf(group: Element): HTMLElement {
    return group.querySelector<HTMLElement>('[cmdk-group-heading]')!
  }

  /** The element that holds the items of a group. */
  groupItemsOf(group: Element): HTMLElement {
    return group.querySelector<HTMLElement>('[cmdk-group-items]')!
  }

  /** Clicks the item with this value with ⌘ held, as to open a link elsewhere. */
  async metaClick(value: string): Promise<void> {
    await click(this.item(value), { metaKey: true })
  }
}
