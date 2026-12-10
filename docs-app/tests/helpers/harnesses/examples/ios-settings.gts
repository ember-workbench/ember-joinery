import { render } from '@ember/test-helpers'
import {
  AlertDialogHarness,
  AppShellHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  SwitchHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The shell, as a page object: the frame, its stack, its bar, the rows and the alert. */
export class Shell extends AppShellHarness {
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(AlertDialogHarness) declare alert: AlertDialogHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }

  /** The value that a row shows at its end. */
  valueOf(title: string): string {
    return this.row(title).actions.textContent!.trim()
  }

  /** The switch of a row. */
  toggle(title: string): SwitchHarness {
    return this.row(title).find(SwitchHarness)
  }

  /** The group around a row. */
  groupOf(title: string): HTMLElement {
    return this.row(title).element.parentElement!
  }

  /** Whether the groups scroll. */
  get mainScrolls(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }

  /** The groups: each is a section with its header as its name. */
  get groups(): (string | null)[] {
    return [...this.main.querySelectorAll('section')].map(group => group.getAttribute('aria-label'))
  }
  /** The number of `main` landmarks in the shell. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the shell. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-test-jn="item"]')
}
