import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import type { ComponentLike } from '@glint/template'
import { StageHarness } from 'docs-app/tests/helpers/harnesses/integration/shell-styles'

/*
 * The guide and the demo have no Tailwind preflight, and Joinery's reset covers only its parts
 * (`[data-slot]` and what it holds). A layout component (App Shell, Split View) wraps the
 * caller's content without the reset, so a shell's own markup in it must not rely on
 * preflight: a border names its colour, and a box sized to its parent sizes from its border edge.
 */
const shells = import.meta.glob<{ default: ComponentLike }>('../../app/examples/*.gts', {
  eager: true,
})
const SHELL = /\/((?:web|macos|ipados|ios)-[a-z0-9-]+)\.gts$/
module('Integration | shell styles', function (hooks) {
  setupRenderingTest(hooks)

  for (const [path, module_] of Object.entries(shells)) {
    const name = SHELL.exec(path)?.[1]
    if (!name) continue
    const Shell = module_.default

    test(`${name}: its own borders and boxes do not rely on Tailwind's preflight`, async function () {
      // In a stage, as the guide shows it: the guide's own box-sizing reset stops there.
      await render(
        <template>
          <div class="guide-stage"><Shell /></div>
        </template>,
      )
      await new StageHarness().read('reliesOnPreflight').should.eql([])
    })
  }
})
