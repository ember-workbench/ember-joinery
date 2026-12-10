import { click, render } from '@ember/test-helpers'
import {
  ButtonHarness,
  NavigationBarHarness,
  SplitViewHarness,
  ToggleGroupHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The helpdesk, as a page object: the queues, the conversations and the open conversation. */
export class Helpdesk extends SplitViewHarness {
  @child(NavigationBarHarness, 'conversations') declare listBar: NavigationBarHarness
  @child(NavigationBarHarness, 'conversation') declare detailBar: NavigationBarHarness

  /** The "Columns" control, which sets the view's `@mode`. */
  @child(ToggleGroupHarness) declare modes: ToggleGroupHarness

  #links(attribute: string): HTMLAnchorElement[] {
    return [...this.element.querySelectorAll<HTMLAnchorElement>(`a[${attribute}]`)]
  }

  /** The name of each queue, in order. */
  get queues(): string[] {
    return this.#links('data-queue').map(link => link.getAttribute('data-queue')!)
  }

  get currentQueue(): string | null {
    const link = this.#links('data-queue').find(
      candidate => candidate.getAttribute('aria-current') === 'page',
    )
    return link?.getAttribute('data-queue') ?? null
  }

  async pickQueue(name: string): Promise<void> {
    await click(this.#links('data-queue').find(link => link.getAttribute('data-queue') === name)!)
  }

  /** The subject of each conversation in the list, in order. */
  get subjects(): string[] {
    return this.#links('data-ticket').map(link => text(link.querySelector('[data-ticket-subject]')))
  }

  /** The subject of the conversation that the list marks as open. */
  get currentSubject(): string | null {
    const link = this.#links('data-ticket').find(
      candidate => candidate.getAttribute('aria-current') === 'true',
    )
    return link ? text(link.querySelector('[data-ticket-subject]')) : null
  }

  ticketLink(subject: string): HTMLAnchorElement {
    return this.#links('data-ticket').find(
      link => text(link.querySelector('[data-ticket-subject]')) === subject,
    )!
  }

  async openTicket(subject: string): Promise<void> {
    await click(this.ticketLink(subject))
  }

  /** The back button of a column. A compact view renders each column, and shows one. */
  backButtonIn(column: 'content' | 'detail'): ButtonHarness {
    const own = this.column(column)
    return this.findAll(ButtonHarness).find(
      button =>
        own.contains(button.element) && button.element.hasAttribute('data-jn-split-view-back'),
    )!
  }

  get messages(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-message]')]
  }

  /** The element in the detail column that scrolls the messages. */
  get detailBody(): Element {
    return this.detail.firstElementChild!
  }

  /** The view's width, as layout gives it. */
  get width(): number {
    return this.element.offsetWidth
  }

  /** The height of an element on the page. */
  heightOf(element: Element): number {
    return element.getBoundingClientRect().height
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
  return new GuideFrame().phoneBody('[data-jn-split-view]')
}
