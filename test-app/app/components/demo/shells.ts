import { tracked } from '@glimmer/tracking'
import type { ComponentLike } from '@glint/template'

/**
 * The guide's shells, as the demo shows them. `scripts/copy-shells.mjs` copies each from
 * docs-app/app/examples into app/shells (generated, not committed) before the app builds, as an
 * app copies a shell in; each loads when its route is first visited.
 */
const modules = import.meta.glob<{ default: ComponentLike }>('../../shells/*.gts')

/** What the guide calls each family a shell's name starts with. */
export const FAMILIES: Record<string, string> = {
  web: 'Web',
  macos: 'macOS',
  ipados: 'iPadOS',
  ios: 'iOS',
}

/** Every shell's name, A–Z: `macos-three-pane`. */
export const SHELLS: string[] = Object.keys(modules)
  .map(path => path.slice(path.lastIndexOf('/') + 1, -'.gts'.length))
  .sort()

/** A shell's title, from its name: `macos-three-pane` is `Three Pane`. */
export function shellTitle(name: string): string {
  return name
    .split('-')
    .slice(1)
    .map(word => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ')
}

/** The shells, grouped by family in the guide's order. */
export function shellGroups(): { family: string; shells: { name: string; title: string }[] }[] {
  return Object.entries(FAMILIES)
    .map(([prefix, family]) => ({
      family,
      shells: SHELLS.filter(name => name.split('-')[0] === prefix).map(name => ({
        name,
        title: shellTitle(name),
      })),
    }))
    .filter(group => group.shells.length > 0)
}

/** A shell's component, or `undefined` for a name the guide has no shell for. */
export async function loadShell(name: string): Promise<ComponentLike | undefined> {
  const load = Object.entries(modules).find(([path]) => path.endsWith(`/${name}.gts`))?.[1]
  return load ? (await load()).default : undefined
}

/** What the switcher sets for the whole demo. */
class DemoState {
  /** Whether the demo asks for glass: `data-jn-material="glass"` on its root. */
  @tracked glass = false
}

export const demo = new DemoState()
