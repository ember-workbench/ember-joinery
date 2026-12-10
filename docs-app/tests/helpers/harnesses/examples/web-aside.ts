import { click, getRootElement, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  InspectorHarness,
  PageHarness,
  Harness,
  SelectHarness,
  SidebarHarness,
  TableHarness,
  child,
} from '@ember-joinery/test-support'

/** The guide's example frame, with its width switcher. */
export class Frame extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The body of the frame at 375px, once it shows. */
  get phoneBody(): HTMLElement | undefined {
    const frame = this.element.querySelector<HTMLIFrameElement>('iframe[width="375"]')
    return frame?.contentDocument?.body
  }

  /** Shows the example at 375px, and waits for the inspector in the frame. */
  async showPhone(): Promise<HTMLElement> {
    await click(this.element.querySelector('[data-test-example-width="375"]')!)
    await waitUntil(() => this.phoneBody?.querySelector('[data-jn-inspector]'))
    return this.phoneBody!
  }
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
export class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(InspectorHarness, 'order') declare inspector: InspectorHarness
  @child(PageHarness) declare page: PageHarness
  @child(TableHarness) declare table: TableHarness
  @child(SelectHarness, 'status') declare status: SelectHarness

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** Whether the Sidebar is in the frame's sidebar region. */
  get sidebarInRegion(): boolean {
    return this.frame.sidebar.contains(this.container)
  }

  /** Whether the sidebar's trigger is in the page header's nav. */
  get triggerInHeader(): boolean {
    return this.page.nav.contains(this.trigger)
  }

  /** Whether the inspector's trigger is in the page header's actions. */
  get inspectorTriggerInHeader(): boolean {
    return this.page.actions.contains(this.inspector.trigger)
  }

  /** The height of the inspector's trigger, in pixels. */
  get inspectorTriggerHeight(): number {
    return this.inspector.trigger!.getBoundingClientRect().height
  }

  /** The button of a row, by the id of its order. */
  order(id: string): ButtonHarness {
    return this.page.findAll(ButtonHarness).find(button => button.text === id)!
  }
}
