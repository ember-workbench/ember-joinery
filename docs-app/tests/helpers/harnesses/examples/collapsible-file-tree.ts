import {
  ButtonHarness,
  CardHarness,
  CollapsibleHarness,
  TabsHarness,
  child,
} from '@ember-joinery/test-support'

/** The file tree: a page object, with its tabs and its folders and files found by name. */
export class FileTree extends CardHarness {
  @child(TabsHarness) declare tabs: TabsHarness

  /** The folders shown now (each a collapsible), by name. */
  get folders(): string[] {
    return this.findAll(CollapsibleHarness)
      .filter(folder => folder.trigger.checkVisibility())
      .map(folder => folder.label)
  }

  /** The files shown now (each a link Button), by name. */
  get files(): string[] {
    return this.findAll(ButtonHarness)
      .filter(button => button.variant === 'link' && button.element.checkVisibility())
      .map(button => button.label)
  }

  /** The width of the tab list. */
  get tabListWidth(): number {
    return this.tabs.list.offsetWidth
  }

  /** The width inside the header's padding. */
  get headerInnerWidth(): number {
    const style = getComputedStyle(this.header)
    return this.header.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight)
  }

  /** The chevron in the trigger of the folder with this name. */
  chevronOf(name: string): SVGElement {
    return this.folder(name).trigger.querySelector('svg')!
  }

  /** Ends the turn of a folder's chevron, so a test reads where it stops. */
  finishTurn(name: string): void {
    for (const animation of this.chevronOf(name).getAnimations()) animation.finish()
  }

  /** The folder with this name. */
  folder(name: string): CollapsibleHarness {
    const folder = this.findAll(CollapsibleHarness).find(each => each.label === name)
    if (!folder) throw new Error(`no folder named ${name}`)
    return folder
  }
}

export const TOP_FILES = [
  'app.tsx',
  'layout.tsx',
  'globals.css',
  'package.json',
  'tsconfig.json',
  'README.md',
  '.gitignore',
]
