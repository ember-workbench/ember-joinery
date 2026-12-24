import { NavigationMenuHarness } from '@ember-joinery/test-support'

/** The menu, with the titles of the links in an item's content. */
export class DocsNavigation extends NavigationMenuHarness {
  /** The title of each link in the content of the item `label`, without its description. */
  linkTitles(label: string): (string | null)[] {
    return this.item(label).linkElements.map(
      link => link.querySelector('.font-medium')?.textContent ?? null,
    )
  }
}
