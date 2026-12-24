import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  Harness,
  InputHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  ToolbarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'

/** The shell, as a page object: the frame, its stack, its bar and the toolbar at the bottom. */
export class Shell extends AppShellHarness {
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(ToolbarHarness) declare tools: ToolbarHarness
  @child(InputHarness) declare search: InputHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A message in the list, by its sender. */
  row(sender: string): ItemHarness {
    return this.rows.find(row => row.title === sender)!
  }

  /** A button of the toolbar, by its name. */
  tool(label: string): ButtonHarness {
    return this.tools.findAll(ButtonHarness).find(button => button.label === label)!
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the toolbar is inside the footer. */
  get toolbarInFooter(): boolean {
    return this.footer.contains(this.tools.element)
  }

  /** Whether the content holds more than it shows. */
  get contentOverflows(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }

  /** The height of the window that the shell is in. */
  get viewHeight(): number {
    return this.element.ownerDocument.defaultView!.innerHeight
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
  return new ExampleBlock().showAt(375, '[data-test-jn="item"]')
}
