import { ContextMenuHarness } from '@ember-joinery/test-support'

/** The context menu, with the groups in its content. */
export class GroupedMenu extends ContextMenuHarness {
  get groups(): Element[] {
    return Array.from(this.content?.querySelectorAll('[role=group]') ?? [])
  }
}
