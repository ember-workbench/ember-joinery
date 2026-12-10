import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  CardHarness,
  DropdownMenuHarness,
  PageHarness,
  SelectHarness,
  SidebarHarness,
  TableHarness,
  TabsHarness,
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
  @child(TabsHarness) declare tabs: TabsHarness
  @child(SelectHarness) declare range: SelectHarness
  @child(TableHarness) declare activity: TableHarness
  @child(DropdownMenuHarness) declare user: DropdownMenuHarness

  /** The four metric cards. */
  get metrics(): CardHarness[] {
    return this.page.findAll(CardHarness).slice(0, 4)
  }

  /** The bar chart: an image with a text alternative. */
  get chart(): HTMLElement {
    return this.page.body.querySelector<HTMLElement>('[role="img"]')!
  }

  /** The number of `<main>` landmarks in the shell. */
  get mainCount(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `<h1>` headings in the shell. */
  get h1Count(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The region the table scrolls sideways in. */
  get activityRegion(): HTMLElement {
    return this.activity.element.closest<HTMLElement>('[role="region"]')!
  }

  /** Whether the table is wider than its region, so that the region scrolls. */
  get activityScrolls(): boolean {
    return this.activityRegion.scrollWidth > this.activityRegion.clientWidth
  }

  /** The height of the sidebar's trigger now. */
  get triggerHeight(): number {
    return this.trigger.getBoundingClientRect().height
  }

  /** The element that names the region, by its `aria-labelledby`. */
  get activityName(): HTMLElement {
    const id = this.activityRegion.getAttribute('aria-labelledby')!
    return this.element.ownerDocument.getElementById(id)!
  }
}
