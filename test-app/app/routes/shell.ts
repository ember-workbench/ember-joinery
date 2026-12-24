import Route from '@ember/routing/route'
import type { ComponentLike } from '@glint/template'
import { loadShell } from '../components/demo/shells.ts'

export interface ShellModel {
  /** The shell's name, from the address: /shells/macos-three-pane. */
  name: string
  /** Its component, or `undefined` when the guide has no shell by that name. */
  component: ComponentLike | undefined
}

/** One of the guide's shells, on the whole screen: /shells/<name>. */
export default class ShellRoute extends Route {
  async model({ name }: { name: string }): Promise<ShellModel> {
    return { name, component: await loadShell(name) }
  }
}
