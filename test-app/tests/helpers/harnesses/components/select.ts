import { SelectHarness } from '@ember-joinery/test-support'

/** The styled select, with the elements inside its parts that a test of its look reads. */
export class SelectParts extends SelectHarness {
  /** The value slot in the trigger. */
  get valueSlot(): HTMLElement | null {
    return this.trigger.querySelector('[data-slot="select-value"]')
  }

  /** The icon part in the trigger. */
  get triggerIcon(): HTMLElement | null {
    return this.trigger.querySelector('[data-test-jn-part="icon"]')
  }

  /** The svg in the trigger: its chevron. */
  get chevron(): SVGSVGElement | null {
    return this.trigger.querySelector('svg')
  }

  /** The viewport in the open content. */
  get contentViewport(): HTMLElement | null {
    return this.content?.querySelector('.jn-select-viewport') ?? null
  }

  /** The first group in the open content. */
  get firstGroup(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="select-group"]') ?? null
  }

  /** The first group label in the open content. */
  get firstLabel(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="select-label"]') ?? null
  }

  /** The first separator in the open content. */
  get separator(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="select-separator"]') ?? null
  }

  /** The check mark box of the option `value`. */
  indicatorOf(value: string): HTMLElement | null {
    return this.option(value).querySelector('.jn-select-item-indicator')
  }

  /** The svg check mark in the option `value`, or `null` while it is not chosen. */
  checkOf(value: string): SVGSVGElement | null {
    return this.indicatorOf(value)?.querySelector('svg') ?? null
  }

  /** The text part of the option `value`. */
  optionTextOf(value: string): HTMLElement | null {
    return this.option(value).querySelector('[data-test-jn-part="option-text"]')
  }

  /** The svg chevron in the scroll-down button. */
  get scrollDownChevron(): SVGSVGElement | null {
    return this.part('scroll-down-button').querySelector('svg')
  }
}
