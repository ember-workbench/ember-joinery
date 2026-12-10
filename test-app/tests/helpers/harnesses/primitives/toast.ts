import { triggerEvent } from '@ember/test-helpers'
import { ToastHarness } from '@ember-joinery/test-support'

/** A toast, with what sonner and the test's own components put in its parts. */
export class ToastPartsHarness extends ToastHarness {
  /** The `<svg>` in its icon, or `null`. */
  get iconSvg(): SVGElement | null {
    return this.icon?.querySelector('svg') ?? null
  }

  /** The spinner that sonner shows in the icon of a loading toast, or `null`. */
  get loadingWrapper(): HTMLElement | null {
    return this.icon?.querySelector<HTMLElement>('.sonner-loading-wrapper') ?? null
  }

  /** The bars of that spinner. */
  get loadingBars(): Element[] {
    return [...(this.icon?.querySelectorAll('.sonner-loading-bar') ?? [])]
  }

  /** The body of a custom toast (`data-test-custom`), or `null`. */
  get customBody(): Element | null {
    return this.element.querySelector('[data-test-custom]')
  }

  /** The dismiss button of a custom toast (`data-test-dismiss`), or `null`. */
  get dismissButton(): Element | null {
    return this.element.querySelector('[data-test-dismiss]')
  }

  /** The test's title component (`data-test-title`) in its title, or `null`. */
  get titleComponent(): Element | null {
    return this.part('title').querySelector('[data-test-title]')
  }

  /** The test's title component (`data-test-title`) in its description, or `null`. */
  get descriptionComponent(): Element | null {
    return this.part('description').querySelector('[data-test-title]')
  }

  /** The test's icon component (`data-test-icon`) in its icon, or `null`. */
  get iconComponent(): Element | null {
    return this.icon?.querySelector('[data-test-icon]') ?? null
  }

  /** The test's action component (`data-test-action`), or `null`. */
  get actionComponent(): Element | null {
    return this.element.querySelector('[data-test-action]')
  }

  /** The icon from the Toaster's `@icons` (`data-test-mine`) in its icon, or `null`. */
  get customIcon(): Element | null {
    return this.icon?.querySelector('[data-test-mine]') ?? null
  }

  /**
   * Sends one pointer event to it, one step of a drag that the test moves itself. It uses
   * `triggerEvent`, because the test needs these exact events and nothing more.
   */
  async sendPointer(type: string, init: Parameters<typeof triggerEvent>[2]): Promise<void> {
    await triggerEvent(this.element, type, init)
  }
}
