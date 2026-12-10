import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  Harness,
  InputGroupHarness,
  InspectorHarness,
  MessageHarness,
  MessageScrollerHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  TabBarHarness,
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
  return new ExampleBlock().showAt(375, '[data-test-jn="tab-bar"]')
}

/** The shell, as a page object: the frame is its root. */
export class Shell extends AppShellHarness {
  @child(InspectorHarness, 'details') declare inspector: InspectorHarness
  @child(MessageScrollerHarness) declare scroller: MessageScrollerHarness
  @child(InputGroupHarness) declare composer: InputGroupHarness
  @child(TabBarHarness) declare tabs: TabBarHarness
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  /** The number of `<main>` and of `<h1>` elements in the shell. */
  count(tag: 'main' | 'h1'): number {
    return this.element.querySelectorAll(tag).length
  }

  /** The name of a conversation's link. */
  name(link: Element): string {
    return link.querySelector('[data-name]')!.textContent!.trim()
  }

  /** The links of the conversations: in the sidebar, or in the first screen of the Chats tab. */
  get channels(): HTMLElement[] {
    const region = this.has('sidebar') ? this.sidebar : this.main
    return [...region.querySelectorAll<HTMLElement>('ul a')]
  }

  get channelNames(): string[] {
    return this.channels.map(link => this.name(link))
  }

  channel(label: string): HTMLElement {
    return this.channels.find(link => this.name(link) === label)!
  }

  /** The bar of the conversation: its name and the inspector's trigger. */
  get conversationBar(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-conversation-bar]')!
  }

  /** The heading of the conversation, in its bar. */
  get conversationTitle(): HTMLElement {
    return this.conversationBar.querySelector<HTMLElement>('h1')!
  }

  get messages(): MessageHarness[] {
    return this.scroller.findAll(MessageHarness)
  }

  /** Whether the tab bar is inside the footer. */
  get tabBarInFooter(): boolean {
    return this.footer.contains(this.tabs.element)
  }

  async send(text: string): Promise<void> {
    await this.composer.fillIn(text)
    await this.composer.find(ButtonHarness).click()
    await this.scroller.settle()
  }
}
