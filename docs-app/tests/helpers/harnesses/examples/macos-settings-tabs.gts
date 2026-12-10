import { render } from '@ember/test-helpers'
import {
  TabsHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element) => (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the tabs are its root, and the window is in them. */
export class Shell extends TabsHarness {
  @child(WindowFrameHarness) declare frame: WindowFrameHarness
  @child(TitleBarHarness) declare bar: TitleBarHarness

  /** The backdrop that the window is on. */
  get backdrop(): HTMLElement {
    return this.element.closest<HTMLElement>('[data-backdrop]')!
  }

  /** The icon of a tab. */
  iconOf(value: string): SVGElement {
    return this.trigger(value).querySelector('svg')!
  }

  /** The text of a tab, below its icon. */
  labelOf(value: string): HTMLElement {
    return this.trigger(value).querySelector('span')!
  }

  /** The text of each tab, in order. */
  get triggerTexts(): string[] {
    return this.triggers.map(text)
  }

  /** Whether the window is as wide as the page it is in. */
  get fillsWidth(): boolean {
    const frame = this.frame.element
    return frame.getBoundingClientRect().width === frame.ownerDocument.body.clientWidth
  }

  /** Whether the window is as tall as the page it is in, or taller. */
  get fillsHeight(): boolean {
    const frame = this.frame.element
    return frame.getBoundingClientRect().height >= frame.ownerDocument.documentElement.clientHeight
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.frame.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.frame.element.querySelectorAll('h1').length
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-window-frame]')
}
