import { click, getRootElement } from '@ember/test-helpers'
import { ResizableHarness } from '@ember-joinery/test-support'

/** The layout, with the saved sizes that the example shows under it. */
export class SavedLayout extends ResizableHarness {
  get saved(): HTMLOutputElement {
    return getRootElement().querySelector('output')!
  }

  /** Presses the Hide button in the file list. */
  async hideFiles(): Promise<void> {
    await click(this.panel('files').querySelector('button')!)
  }
}
