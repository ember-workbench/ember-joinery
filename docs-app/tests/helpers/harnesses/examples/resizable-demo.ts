import { ResizableHarness } from '@ember-joinery/test-support'

/** A resizable group, with the grip icon of each handle. */
export class GripResizable extends ResizableHarness {
  grip(index: number): Element | null {
    return this.handle(index).querySelector('.jn-resizable-handle-icon')
  }
}
