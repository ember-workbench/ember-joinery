import { render } from '@ember/test-helpers'
import { AppShellHarness, ButtonHarness, InputHarness } from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

export const text = (element: Element | null) =>
  (element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-app-shell-main] h1')
}

/** The shell, as a page object: the brand panel and the sign-in form. */
export class AuthSplit extends AppShellHarness {
  /** The brand panel: the shell's sidebar region, as an `<aside>`. */
  get brand(): HTMLElement {
    return this.sidebar
  }

  /** The quote in the brand panel. */
  get quote(): HTMLElement | null {
    return this.brand.querySelector('blockquote')
  }

  /** The title of the form: the shell's one `<h1>`. */
  get heading(): HTMLElement | null {
    return this.main.querySelector('h1')
  }

  /** Whether the shell has a `<nav>`. */
  get hasNavigation(): boolean {
    return this.element.querySelector('nav') !== null
  }

  /** The link to the sign-up page. */
  get signUp(): HTMLElement | null {
    return this.main.querySelector('[data-auth-sign-up]')
  }

  /** The elements in the shell that are materials. */
  get materials(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('.jn-material')]
  }

  get email(): InputHarness {
    return new InputHarness({ within: this.main, index: 0 })
  }

  get password(): InputHarness {
    return new InputHarness({ within: this.main, index: 1 })
  }

  get submit(): ButtonHarness {
    return new ButtonHarness({ name: 'sign-in', within: this.main })
  }

  get sso(): ButtonHarness {
    return new ButtonHarness({ name: 'sso', within: this.main })
  }

  get status(): string {
    return text(this.main.querySelector('[role="status"]'))
  }
}
