import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  ContextMenuHarness,
  DropdownMenuHarness,
  ItemHarness,
  NavigationBarHarness,
  PullToRefreshHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** A row of the list: its More menu, and the menu of a right click or a long press. */
export class Row extends ItemHarness {
  @child(DropdownMenuHarness) declare more: DropdownMenuHarness

  get context(): ContextMenuHarness {
    return new ContextMenuHarness({ within: this.element.closest('li')! })
  }

  get isUnread(): boolean {
    return this.media.textContent!.includes('Unread')
  }
}

/** The shell, as a page object: the frame, its bar, the pull to refresh and the rows. */
export class Shell extends AppShellHarness {
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(PullToRefreshHarness) declare pull: PullToRefreshHarness

  get rows(): Row[] {
    return this.findAll(Row)
  }

  /** A row, by its title. */
  row(title: string): Row {
    return this.rows.find(row => row.title === title)!
  }

  /** The headers of the sections. */
  get headers(): HTMLElement[] {
    return [...this.main.querySelectorAll<HTMLElement>('h2')]
  }

  /** The text of each section header, in order. */
  get headerTexts(): (string | undefined)[] {
    return this.headers.map(header => header.textContent?.trim())
  }

  /** Whether the list is taller than the content that scrolls it. */
  get mainScrolls(): boolean {
    return this.main.scrollHeight > this.main.clientHeight
  }

  /** A button of the bar, by its name. */
  action(label: string): ButtonHarness {
    return this.bar.findAll(ButtonHarness).find(button => button.label === label)!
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
