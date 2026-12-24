import { DocumentHarness } from '@ember-joinery/test-support'

/** The page, with the wrapper that the drawer scales and the inline styles it sets. */
export class Page extends DocumentHarness {
  get wrapper(): HTMLElement {
    return document.querySelector<HTMLElement>('[data-vaul-drawer-wrapper]')!
  }

  /** The wrapper's inline transform. */
  get transform(): string {
    return this.wrapper.style.transform
  }

  /** The scale in the wrapper's inline transform. */
  get scale(): number {
    return Number(/^scale\(([\d.]+)\)/.exec(this.transform)?.[1])
  }

  /** The wrapper's inline border radius. */
  get radius(): string {
    return this.wrapper.style.borderRadius
  }

  /** The body's inline background colour. */
  get bodyBackground(): string {
    return this.body.style.backgroundColor
  }
}
