// The shared look of the Workbench guides (app/styles/workbench-guide.css, written by the footer
// kit) as a Vite plugin with one virtual module, `virtual:workbench-guide.css`.
//
// The file of the kit has no cascade layer, and its rules for headings and tables apply to the
// whole page. In this guide such a rule would win over the components in the previews. So the
// module puts the file in the `guide` layer, below Joinery's own, and stops it at each stage
// (`.guide-stage`), as app/styles/app.css does for its own rules.

import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { scopeRoot } from './joinery-css.mjs'

const ID = 'virtual:workbench-guide.css'
const FILE = fileURLToPath(new URL('app/styles/workbench-guide.css', import.meta.url))

/**
 * The style sheet in the layer of the guide, outside each preview. In an `@scope`, `:root` and
 * `html` do not match the root of the scope: only `:scope` does.
 */
export function scopedGuide(sheet) {
  const css = scopeRoot(sheet).replace(/^html(?=\s*\{)/gm, ':scope')
  return `@layer guide {\n@scope (:root) to (.guide-stage) {\n${css}\n}\n}\n`
}

export function workbenchGuideCss() {
  return {
    name: 'workbench-guide-css',
    resolveId(id) {
      if (id === ID) return ID
    },
    load(id) {
      if (id !== ID) return
      this.addWatchFile(FILE)
      return scopedGuide(readFileSync(FILE, 'utf8'))
    },
  }
}
