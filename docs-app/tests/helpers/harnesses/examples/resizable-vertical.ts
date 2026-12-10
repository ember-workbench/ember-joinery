import { ResizableHarness } from '@ember-joinery/test-support'

/** The layout, with its heights as layout gives them and the icon of a handle. */
export class VerticalLayout extends ResizableHarness {
  get height(): number {
    return this.element.offsetHeight
  }

  /** The height inside the borders. */
  get innerHeight(): number {
    return this.element.clientHeight
  }

  handleIcon(index = 0): Element | null {
    return this.handle(index).querySelector('.jn-resizable-handle-icon')
  }
}
