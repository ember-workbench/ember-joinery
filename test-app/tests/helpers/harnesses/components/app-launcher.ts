import { AppLauncherHarness, ButtonHarness } from '@ember-joinery/test-support'

/** The launcher: a page object, with the button in the free content of an app. */
export class Apps extends AppLauncherHarness {
  /** The button in this app. */
  buttonOf(name: string): ButtonHarness {
    return new ButtonHarness({ within: this.app(name) })
  }

  /** The element that gets a press at a point of an app, from its top left corner. */
  pressedAt(name: string, x: number, y: number): Element | null {
    const box = this.app(name).getBoundingClientRect()
    return document.elementFromPoint(box.left + x, box.top + y)
  }

  /** The element that gets a press in the middle of an element. */
  pressedIn(element: Element): Element | null {
    const box = element.getBoundingClientRect()
    return document.elementFromPoint(box.left + box.width / 2, box.top + box.height / 2)
  }
}
