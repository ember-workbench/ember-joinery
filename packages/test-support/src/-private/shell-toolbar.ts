import type { Harness } from '../harness.ts'
import { ShellToolbarHarness } from '../shell-toolbar.ts'

/** A set of buttons of the rail. */
export type RailSetName = 'main' | 'menu' | 'modal' | 'none'

/** Whether the root renders the shell toolbar: it is the root's own child. */
export function hasShellToolbar(root: Harness): boolean {
  return root.element.querySelector(':scope > [data-jn-shell-toolbar]') !== null
}

/** The root's shell toolbar. Throws when it renders none. */
export function shellToolbarOf(root: Harness): ShellToolbarHarness {
  if (!hasShellToolbar(root)) throw new Error(`Joinery harness: no toolbar in ${root}`)
  return new ShellToolbarHarness({ within: root })
}
