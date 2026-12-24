import { click, getRootElement, render, waitUntil } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  Harness,
  InputHarness,
  ProgressHarness,
  RadioGroupHarness,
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

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new ExampleBlock().showAt(375, '[data-onboarding-actions]')
}

/** The flow, as a page object: the step indicator, the step and the buttons. */
export class Onboarding extends AppShellHarness {
  @child(ProgressHarness) declare progress: ProgressHarness
  @child(RadioGroupHarness) declare plan: RadioGroupHarness

  /** The polite live region: "Step 2 of 4". */
  get status(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[role="status"]')!
  }

  get heading(): HTMLElement {
    return this.main.querySelector('h1')!
  }

  get inputs(): InputHarness[] {
    return this.findAll(InputHarness)
  }

  /** The bar that holds Back, Skip and Continue. */
  get actions(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[data-onboarding-actions]')!
  }

  /** The summary of the answers on the last step. */
  get summary(): string {
    return (this.main.querySelector('dl')?.textContent ?? '').replace(/\s+/g, ' ').trim()
  }

  /** Whether Continue is 44px high or more. */
  get isContinueTall(): boolean {
    return this.button('continue').element.getBoundingClientRect().height >= 44
  }

  /** Takes away the glass that the test's wrapper asks for. */
  removeGlass(): void {
    this.element.closest('[data-jn-material]')!.removeAttribute('data-jn-material')
  }

  button(name: 'back' | 'skip' | 'continue' | 'add-invite'): ButtonHarness {
    return new ButtonHarness({ name, within: this.main })
  }
}
