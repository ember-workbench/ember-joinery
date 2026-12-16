import { click, render } from '@ember/test-helpers'
import {
  ButtonHarness,
  InputHarness,
  SplitViewHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element) => (element.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The shell, as a page object: the window is its root, and the split view is in its body. */
export class Shell extends WindowFrameHarness {
  @child(SplitViewHarness) declare view: SplitViewHarness
  @child(TitleBarHarness, 'main') declare bar: TitleBarHarness
  @child(InputHarness) declare filter: InputHarness

  /** The links of the source list, in order. */
  get links(): HTMLElement[] {
    return [...this.view.sidebar.querySelectorAll<HTMLElement>('a')]
  }

  link(name: string): HTMLElement {
    return this.links.find(link => text(link) === name)!
  }

  /** Opens a folder with its link. */
  async openFolder(name: string): Promise<void> {
    await click(this.link(name))
  }

  /** The labels of the groups of the source list, in order. */
  get groupLabels(): string[] {
    return [...this.view.sidebar.querySelectorAll('[data-group-label]')].map(text)
  }

  /** A button of the title bar, by its name. */
  action(label: string): ButtonHarness {
    return this.bar.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The names of the links, in order. */
  get linkNames(): string[] {
    return this.links.map(text)
  }

  /** The height of the Back button of the split view. */
  get backButtonHeight(): number {
    return this.view.backButton!.getBoundingClientRect().height
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the sidebar toggle is in the title bar. */
  get toggleIsInBar(): boolean {
    return this.bar.leading!.contains(this.view.sidebarToggle)
  }

  /** Whether the sidebar toggle is in the shell rail. */
  get toggleIsInRail(): boolean {
    return this.shellToolbar.element.querySelector('[data-jn-split-view-toggle]') !== null
  }

  /** The titles of the notes that the content area shows. */
  get notes(): string[] {
    return [...this.view.detail.querySelectorAll('article h2')].map(text)
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}
