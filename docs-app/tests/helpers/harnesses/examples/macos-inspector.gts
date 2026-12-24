import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import {
  ButtonHarness,
  Harness,
  InspectorHarness,
  StatusBarHarness,
  TabsHarness,
  TitleBarHarness,
  ToolbarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the inspector is its root, and the window is its content. */
export class Shell extends InspectorHarness {
  @child(WindowFrameHarness) declare frame: WindowFrameHarness
  @child(TitleBarHarness) declare bar: TitleBarHarness
  @child(ToolbarHarness) declare toolbar: ToolbarHarness
  @child(StatusBarHarness) declare status: StatusBarHarness

  /** The tabs of the pane: in the `<aside>`, or in the sheet of a phone. */
  get tabs(): TabsHarness {
    return new TabsHarness({ within: this.pane! })
  }

  /** A button of the status bar, by its name. */
  zoom(label: string): ButtonHarness {
    return this.status.findAll(ButtonHarness).find(button => button.label === label)!
  }

  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the window is inside the inspector's content. */
  get windowInContent(): boolean {
    return this.content.contains(this.frame.element)
  }

  /** Whether the toggle is at the end of the title bar. */
  get toggleInBar(): boolean {
    return Boolean(this.bar.trailing?.contains(this.trigger))
  }

  /** Whether the toolbar is in the title bar's toolbar row. */
  get toolbarInBar(): boolean {
    return Boolean(this.bar.toolbar?.contains(this.toolbar.element))
  }

  /** Whether the toggle is 44px high or more. */
  get isTriggerTall(): boolean {
    return this.trigger!.getBoundingClientRect().height >= 44
  }
}

/** The guide's example block: its width switcher, and the frame that it renders in. */
export class ExampleBlock extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at `width` once it shows `ready`, or `null` until then. */
  frameBody(width: number, ready: string): HTMLElement | null {
    const frame = this.element.querySelector<HTMLIFrameElement>(`iframe[width="${width}"]`)
    const body = frame?.contentDocument?.body
    return body?.querySelector(ready) ? body : null
  }

  /** Shows the example at `width`, and gives the body of its frame once it shows `ready`. */
  async showAt(width: number, ready: string): Promise<HTMLElement> {
    await click(this.element.querySelector(`[data-test-example-width="${width}"]`)!)
    await waitUntil(() => this.frameBody(width, ready))
    return this.frameBody(width, ready)!
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-jn-inspector]')
}
