import { DropdownMenuHarness } from '@ember-joinery/test-support'

/** The menu, with the colours of the theme's tokens. */
export class Menu extends DropdownMenuHarness {
  /** The colour a token resolves to, as computed styles report colours. */
  token(name: string): string {
    const probe = document.createElement('div')
    probe.style.setProperty('color', `var(${name})`)
    document.querySelector('[data-style]')!.append(probe)
    const color = getComputedStyle(probe).color
    probe.remove()
    return color
  }
}
