import { click, render } from '@ember/test-helpers'
import {
  InputHarness,
  InspectorHarness,
  NavigationBarHarness,
  ToggleGroupHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The storyboard, as a page object: the frames of the document and the inspector's fields. */
export class Storyboard extends InspectorHarness {
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get frames(): HTMLButtonElement[] {
    return [...this.content.querySelectorAll<HTMLButtonElement>('button[data-frame]')]
  }

  /** The title of each frame, in order. */
  get titles(): string[] {
    return this.frames.map(item => text(item.querySelector('[data-frame-title]')))
  }

  /** The number of the frame that is selected. */
  get selected(): string | null {
    const item = this.frames.find(candidate => candidate.getAttribute('aria-pressed') === 'true')
    return item?.getAttribute('data-frame') ?? null
  }

  async select(number: number): Promise<void> {
    await click(this.frames[number - 1]!)
  }

  /** The "Title" field of the inspector. The pane must be open. */
  get titleField(): InputHarness {
    return new InputHarness({ within: this.pane! })
  }

  /** The "Shot" control of the inspector. The pane must be open. */
  get shot(): ToggleGroupHarness {
    return new ToggleGroupHarness({ within: this.pane! })
  }

  /** Whether the frames are taller than the content, so that the content scrolls. */
  get contentScrolls(): boolean {
    return this.content.scrollHeight > this.content.clientHeight
  }

  /** The height of the trigger now. */
  get triggerHeight(): number {
    return this.trigger?.getBoundingClientRect().height ?? 0
  }

  /** The storyboard: the `main` landmark of the document. */
  get storyboard(): HTMLElement | null {
    return this.content.querySelector('main')
  }

  /** Takes away the request for glass of the element around the example. */
  dropGlass(): void {
    this.element.parentElement!.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-inspector]')
}
