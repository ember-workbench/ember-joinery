import { ResizableHarness as BaseResizableHarness } from '@ember-joinery/test-support'

/** A resizable group, with the grip that `@withHandle` draws in a handle. */
export class ResizableHarness extends BaseResizableHarness {
  /** The grip in the handle at `index`, or `null` when it has none. */
  grip(index = 0): HTMLElement | null {
    return this.handle(index).querySelector<HTMLElement>('.jn-resizable-handle-icon')
  }

  /** Whether the handle at `index` has focus, so that its focus ring shows. */
  handleHasFocus(index = 0): boolean {
    return this.handle(index).matches(':focus-visible, :focus')
  }
}
