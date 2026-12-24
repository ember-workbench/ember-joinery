import { BadgeHarness, ButtonHarness, CardHarness, child } from '@ember-joinery/test-support'

/** The event card: a page object, with its badge and button declared. */
export class EventCard extends CardHarness {
  @child(BadgeHarness) declare badge: BadgeHarness
  @child(ButtonHarness) declare view: ButtonHarness

  /** The cover image. */
  get cover(): HTMLImageElement {
    return this.element.querySelector('img')!
  }

  /** The cover's layout box, as `offsetTop`, `offsetWidth` and `offsetHeight` give it. */
  get coverLayout(): { top: number; width: number; height: number } {
    const { offsetTop: top, offsetWidth: width, offsetHeight: height } = this.cover
    return { top, width, height }
  }

  /** The header's distance from the top of the card, as `offsetTop` gives it. */
  get headerTop(): number {
    return this.header.offsetTop
  }

  /** The inner width of the card, as `clientWidth` gives it. */
  get innerWidth(): number {
    return this.element.clientWidth
  }

  /** The inner width of the footer, as `clientWidth` gives it. */
  get footerWidth(): number {
    return this.footer.clientWidth
  }

  /** The width of the View Event button, as `offsetWidth` gives it. */
  get viewWidth(): number {
    return this.view.element.offsetWidth
  }
}
