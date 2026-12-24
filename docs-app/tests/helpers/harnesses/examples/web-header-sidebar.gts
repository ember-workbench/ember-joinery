import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  DropdownMenuHarness,
  InputHarness,
  PageHarness,
  SidebarHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-page-title]')
}

/** The shell, as a page object: the sidebar's provider is its root, and the frame is in it. */
export class Shell extends SidebarHarness {
  @child(AppShellHarness) declare frame: AppShellHarness
  @child(PageHarness) declare page: PageHarness
  @child(InputHarness, 'search') declare search: InputHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The height of the sidebar's trigger, which grows in a transition. */
  get triggerHeight(): number {
    return this.trigger.getBoundingClientRect().height
  }

  /** The button of an invoice in the table, by its id. */
  invoice(id: string): ButtonHarness {
    return this.page.findAll(ButtonHarness).find(button => button.text === id)!
  }

  /** The button that shows the search field on a phone ("Search", then "Close search"). */
  get searchToggle(): ButtonHarness {
    return this.frame
      .findAll(ButtonHarness)
      .find(button => ['Search', 'Close search'].includes(button.label))!
  }
}
