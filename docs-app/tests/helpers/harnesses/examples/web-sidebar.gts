import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  BreadcrumbHarness,
  ButtonHarness,
  CardHarness,
  CommandDialogHarness,
  DropdownMenuHarness,
  Harness,
  PageHarness,
  SidebarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'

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

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-jn-page-title]')
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
export class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(PageHarness) declare page: PageHarness
  @child(BreadcrumbHarness) declare breadcrumb: BreadcrumbHarness
  @child(CommandDialogHarness) declare search: CommandDialogHarness

  /** The cards of the page. */
  get cards(): CardHarness[] {
    return this.page.findAll(CardHarness)
  }

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** A button of the header, by the start of its accessible name. */
  headerButton(label: string): ButtonHarness {
    const buttons = this.frame.findAll(ButtonHarness)
    return buttons.find(
      button => this.frame.header.contains(button.element) && button.label.startsWith(label),
    )!
  }

  /** The workspace switcher, in the sidebar's header. */
  get workspace(): DropdownMenuHarness {
    return this.findAll(DropdownMenuHarness)[0]!
  }

  /** The user menu, in the sidebar's footer. */
  get user(): DropdownMenuHarness {
    return this.findAll(DropdownMenuHarness)[1]!
  }

  /** Whether the Sidebar is inside the frame's sidebar region. */
  get sidebarInRegion(): boolean {
    return this.frame.sidebar.contains(this.container)
  }

  /** Whether the trigger is inside the frame's header. */
  get triggerInHeader(): boolean {
    return this.frame.header.contains(this.trigger)
  }

  /** Whether the trigger is 44px high or more. */
  get isTriggerTall(): boolean {
    return this.trigger.getBoundingClientRect().height >= 44
  }
}
