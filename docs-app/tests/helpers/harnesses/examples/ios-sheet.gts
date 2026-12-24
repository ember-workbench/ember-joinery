import { render } from '@ember/test-helpers'
import {
  AppShellHarness,
  ButtonHarness,
  DrawerHarness,
  ItemHarness,
  NavigationBarHarness,
  SheetHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The shell, as a page object: the frame, its bar, the map, the sheet and the cover. */
export class Shell extends AppShellHarness {
  @child(NavigationBarHarness) declare bar: NavigationBarHarness
  @child(DrawerHarness) declare sheet: DrawerHarness
  @child(SheetHarness) declare cover: SheetHarness

  /** The map behind the sheet. */
  get map(): HTMLElement {
    return this.main.querySelector<HTMLElement>('[aria-label="Map"]')!
  }

  /** The pins of the map. */
  get pins(): ButtonHarness[] {
    return all(ButtonHarness, this.map).filter(pin => pin.isPressed !== undefined)
  }

  /** A pin of the map, by the name of its place. */
  pin(name: string): ButtonHarness {
    return button(this.map, name)
  }

  /** The place that the map shows as selected. */
  get selected(): string {
    return this.map.querySelector('[role="status"]')!.textContent!.replace(/\s+/g, ' ').trim()
  }

  /** A button of the sheet, by its name. */
  inSheet(label: string): ButtonHarness {
    return button(this.sheet.content!, label)
  }

  /** The rows of the sheet: one for each place. */
  get rows(): ItemHarness[] {
    return all(ItemHarness, this.sheet.content!)
  }

  /** A button of the cover, by its name. */
  inCover(label: string): ButtonHarness {
    return button(this.cover.content!, label)
  }

  /** Where the top of the sheet is, on the page. */
  get sheetTop(): number {
    return this.sheet.content!.getBoundingClientRect().top
  }

  /** The height of the window the shell is in: the frame's, in the phone test. */
  get viewHeight(): number {
    return this.element.ownerDocument.defaultView!.innerHeight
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

/** Each instance of a component inside an element, also in the frame of the phone test. */
export function all<T extends { exists: boolean }>(
  Type: new (options: { within: Element; index: number }) => T,
  within: Element,
): T[] {
  const found: T[] = []
  for (let index = 0; ; index++) {
    const harness = new Type({ within, index })
    if (!harness.exists) return found
    found.push(harness)
  }
}

export function button(within: Element, label: string): ButtonHarness {
  return all(ButtonHarness, within).find(candidate => candidate.label === label)!
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[aria-label="Map"]')
}
