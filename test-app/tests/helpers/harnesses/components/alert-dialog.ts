import { AlertDialogHarness } from '@ember-joinery/test-support'

/** An alert dialog, with the parts of its content that the harness does not give. */
export class Alert extends AlertDialogHarness {
  /** The content's `<a.Header>`. */
  get header(): HTMLElement | null {
    return this.#slot('alert-dialog-header')
  }

  /** The content's `<a.Footer>`. */
  get footer(): HTMLElement | null {
    return this.#slot('alert-dialog-footer')
  }

  /** The header's `<a.Media>`. */
  get media(): HTMLElement | null {
    return this.#slot('alert-dialog-media')
  }

  /** The icon in the media. */
  get mediaIcon(): SVGElement | null {
    return this.media?.querySelector('svg') ?? null
  }

  /** The element in the content with this `data-slot`. */
  #slot(slot: string): HTMLElement | null {
    return this.content?.querySelector<HTMLElement>(`[data-slot="${slot}"]`) ?? null
  }
}
