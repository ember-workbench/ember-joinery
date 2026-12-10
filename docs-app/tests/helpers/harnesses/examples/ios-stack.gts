import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  ItemHarness,
  NavigationBarHarness,
  NavigationStackHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The shell, as a page object: the frame, its stack, its bar and the rows of the screen. */
export class Shell extends AppShellHarness {
  @child(NavigationStackHarness) declare stack: NavigationStackHarness
  @child(NavigationBarHarness) declare bar: NavigationBarHarness

  get rows(): ItemHarness[] {
    return this.findAll(ItemHarness)
  }

  /** A row, by its title. */
  row(title: string): ItemHarness {
    return this.rows.find(row => row.title === title)!
  }

  /** The names of the buttons in the bar, the back button first. */
  get actions(): string[] {
    return this.barButtons.map(button => button.label)
  }

  /** The buttons in the bar, the back button first. */
  get barButtons(): ButtonHarness[] {
    return this.bar.findAll(ButtonHarness)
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
