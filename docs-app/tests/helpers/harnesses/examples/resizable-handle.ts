import { ResizableHarness } from '@ember-joinery/test-support'

/** The layout, with the grip icon on a handle. */
export class GripLayout extends ResizableHarness {
  grip(index = 0): HTMLElement | null {
    return this.handle(index).querySelector('.jn-resizable-handle-icon')
  }
}
