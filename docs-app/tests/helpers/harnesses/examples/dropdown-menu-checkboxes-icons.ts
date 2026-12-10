import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The menu, with the icons in each item. */
export class PreferencesMenu extends DropdownMenuHarness {
  /** The `<svg>` icons in the item with this label: its own icon, and a check while on. */
  icons(label: string): SVGSVGElement[] {
    return [...this.item(label).querySelectorAll('svg')]
  }
}
