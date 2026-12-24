import { module, test } from 'qunit'
import { render, visit } from '@ember/test-helpers'
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import * as ember from '@ember-joinery/ember'
import * as testSupport from '@ember-joinery/test-support'
import { ButtonHarness, the } from '@ember-joinery/test-support'
import { PageHarness } from '../helpers/harnesses'

/** Every cascade layer the page's style sheets declare, in order. */
function declaredLayers() {
  const layers = []
  const walk = rules => {
    for (const rule of rules) {
      if (rule instanceof CSSLayerStatementRule) layers.push(...rule.nameList)
      else if (rule instanceof CSSLayerBlockRule) {
        layers.push(rule.name)
        walk(rule.cssRules)
      }
    }
  }
  for (const sheet of document.styleSheets) {
    // Cross-origin sheets (a font service, say) can't be read; Joinery's never are.
    let rules
    try {
      rules = sheet.cssRules
    } catch {
      continue
    }
    walk(rules)
  }
  return layers
}

module('Acceptance | smoke', function (hooks) {
  setupApplicationTest(hooks)

  test('Joinery loads next to Tailwind, between its base and its utilities', async function () {
    await visit('/')
    const page = new PageHarness()

    await page.textOf('heading').should.equal('Joinery in a Tailwind app')
    // @ember-joinery/ember imports
    await the(typeof ember).should.equal('object')
    // @ember-joinery/test-support imports
    await the(typeof testSupport).should.equal('object')

    // Tailwind compiled the classes the templates use.
    // font-bold applies
    await page.styleOf('heading', 'font-weight').should.equal('700')

    // The first declaration of a layer fixes its place. Joinery's comes after `base`, so
    // preflight's resets don't undo its rules, and before `utilities`, so a utility class on a
    // component overrides them.
    const layers = declaredLayers()
    const at = name => layers.indexOf(name)
    // joinery.css is loaded
    await the(layers).should.include('joinery')
    // joinery is declared after base
    await the(at('base') !== -1 && at('base') < at('joinery')).should.be.true()
    // joinery is declared before utilities
    await the(at('joinery') < at('utilities')).should.be.true()

    await a11yAudit()
  })

  test("tailwind.css maps the tokens, and a utility class overrides a component's style", async function () {
    await visit('/')
    const page = new PageHarness()
    const save = new ButtonHarness('save')
    // joinery.css styles it
    await save.styleOf('element', 'height').should.equal('32px')

    // text-muted-foreground is shadcn's token, through tailwind.css's @theme inline.
    const muted = await page.styleOf(document.documentElement, '--muted-foreground')
    // tokens.css is loaded
    await the(muted.trim().startsWith('oklch')).should.be.true()
    // text-muted-foreground
    await page.styleOf('intro', 'color').should.not.equal('rgb(0, 0, 0)')

    const up = new ButtonHarness('up')
    const radius = Number.parseFloat(await up.styleOf('element', 'border-top-left-radius'))
    // rounded-full beats the style's radius
    await the(radius).should.be.above(1000)
    await a11yAudit()
  })
})

module('Rendering | the cascade', function (hooks) {
  setupRenderingTest(hooks)

  test("preflight doesn't undo Joinery's rules, and utilities override them", async function () {
    // A rule as joinery.css writes them: zero specificity, in Joinery's layer. Preflight sets
    // padding 0, radius 0 and a transparent background on every button, in `base`.
    const style = document.createElement('style')
    style.textContent = `@layer joinery {
      :where(.probe) { padding: 16px; border-radius: 6px; background-color: rgb(10 20 30); }
    }`
    document.head.append(style)
    try {
      await render(
        <template>
          <button type="button" class="probe">Joinery's rule</button>
          <button type="button" class="probe rounded-none p-1">Overridden</button>
        </template>,
      )
      const page = new PageHarness()
      const [plain, overridden] = page.buttons

      // padding survives preflight
      await page.styleOf(plain, 'padding-top').should.equal('16px')
      // radius survives preflight
      await page.styleOf(plain, 'border-top-left-radius').should.equal('6px')
      // background survives preflight
      await page.styleOf(plain, 'background-color').should.equal('rgb(10, 20, 30)')

      // p-1 overrides the padding
      await page.styleOf(overridden, 'padding-top').should.equal('4px')
      // rounded-none overrides the radius
      await page.styleOf(overridden, 'border-top-left-radius').should.equal('0px')
    } finally {
      style.remove()
    }
  })
})
