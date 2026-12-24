import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { Builder } from 'docs-app/tests/helpers/harnesses/integration/theme-builder'
import { ThemeBuilder } from 'docs-app/components/theme-builder'

/**
 * The builder shows every component's demo, so its audit splits the rules as the guide pages'
 * audit does (see `PAGE_RULES` in tests/acceptance/pages-test.ts). `heading-order` and
 * `landmark-unique` judge the page as a whole, and a demo's headings and landmarks are its
 * component's: the Navigation Stack demo's bar title is an `<h1>`. So these two rules run over
 * the builder's own content, with the demos' previews left out. Every other rule runs on all
 * of it, the previews too.
 */
const PAGE_RULES = ['heading-order', 'landmark-unique']
async function auditBuilder() {
  await a11yAudit({
    rules: Object.fromEntries(PAGE_RULES.map(rule => [rule, { enabled: false as const }])),
  })
  await a11yAudit(
    { include: [['#ember-testing-container']], exclude: [['.example-preview']] },
    { runOnly: PAGE_RULES },
  )
}

/**
 * Renders the builder, and scrolls to the Button page's demo, as a reader would: each demo
 * renders as it nears the viewport.
 */
async function renderBuilder() {
  await render(<template><ThemeBuilder /></template>)
  await new Builder().showDemo('button-demo', 'button')
}

module('Integration | <ThemeBuilder>', function (hooks) {
  setupRenderingTest(hooks)

  test("every component page's demo, in the style and colours picked", async function () {
    await renderBuilder()
    const builder = new Builder()
    // the builder takes the page's width
    await builder.classesOf(document.body).should.include('guide-wide')
    const demos = builder.demos
    // the number of demos
    await the(demos.length).should.be.above(60)
    await the(demos.includes('dialog-demo') && demos.includes('chart-demo')).should.be.true()
    // a block needs a frame of its own
    await the(demos.includes('sidebar-demo')).should.be.false()
    await builder
      .attributeOf(builder.demoLink('button-demo'), 'href')
      .should.match(/components\/button\.md$/)

    await builder.style.read('value').should.equal('nova')
    await builder.attributeOf(builder.stageOf('button-demo'), 'data-style').should.equal('nova')
    await builder.style.select('lyra')
    await builder.attributeOf(builder.stageOf('button-demo'), 'data-style').should.equal('lyra')
    await builder.read('css').should.include("import '@ember-joinery/ember/styles/lyra.css'")

    const primary = builder.token('--primary')
    const neutral = primary.value
    await builder.baseColor.select('mauve')
    // the base colour's tokens
    await primary.read('value').should.not.equal(neutral)
    await builder.read('tokenOn', 'button-demo', '--primary').should.include(primary.value)

    await builder.radius.select('1')
    await builder.read('tokenOn', 'button-demo', '--radius').should.equal('1rem')
    await auditBuilder()
  })

  test('edit a token: every demo takes it, and the CSS has it', async function () {
    await renderBuilder()
    const builder = new Builder()
    await builder.showDemo('badge-demo', 'badge')

    await builder.token('--primary').fillIn('oklch(0.6 0.2 30)')
    // The badge's colours transition, so wait for it to land on the new token.
    const lands = (color: string) =>
      waitUntil(() => getComputedStyle(builder.badge).backgroundColor === color, { timeout: 3000 })
    await lands('oklch(0.6 0.2 30)')
    await builder.styleOf('badge', 'background-color').should.equal('oklch(0.6 0.2 30)')
    await builder.read('css').should.include(':root {\n  --radius: 0.625rem;')
    await builder.read('css').should.include('  --primary: oklch(0.6 0.2 30);')
    await builder.reset.read('isDisabled').should.be.false()

    await builder.token('--primary').fillIn('oklch(0.6 0.2')
    // a half-typed colour is marked
    await builder.token('--primary').read('isInvalid').should.be.true()
    await lands('oklch(0.205 0 0)')
    // and isn't applied: Neutral's is back
    await builder.styleOf('badge', 'background-color').should.equal('oklch(0.205 0 0)')

    // The swatch picks a colour as the browser's colour input does, and writes it as OKLCH.
    await builder.pickSwatch('--primary', '#ff0000')
    await builder.token('--primary').read('value').should.equal('oklch(0.628 0.258 29.234)')
    await builder.token('--primary').read('isInvalid').should.be.false()

    await builder.reset.click()
    // nothing left to reset
    await builder.reset.read('isDisabled').should.be.true()
    await builder.read('css').should.not.include('29.234')
    await auditBuilder()
  })

  test('dark mode: the dark tokens, edited apart from the light ones', async function () {
    await renderBuilder()
    const builder = new Builder()
    const lightBackground = builder.token('--background').value
    await builder.dark.click()
    await builder.dark.read('isChecked').should.be.true()
    await builder.classesOf(builder.stageOf('button-demo')).should.include('dark')
    await builder.token('--background').read('value').should.not.equal(lightBackground)

    await builder.token('--background').fillIn('oklch(0.2 0.02 260)')
    const css = builder.css
    // the dark block
    await the(css).should.include('.dark {\n  --background: oklch(0.2 0.02 260);')
    await the(css).should.include(
      `:root {\n  --radius: 0.625rem;\n  --background: ${lightBackground};`,
    )

    await builder.dark.click()
    // light is as it was
    await builder.token('--background').read('value').should.equal(lightBackground)
    await auditBuilder()
  })

  test('Copy CSS puts the theme on the clipboard', async function () {
    const copied: string[] = []
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    })
    try {
      await renderBuilder()
      const builder = new Builder()
      await builder.token('--ring').fillIn('oklch(0.7 0.15 150)')
      await builder.copy.click()
      await waitUntil(() => copied.length)
      await the(copied[0]).should.equal(builder.css)
      await the(copied[0]).should.include('--ring: oklch(0.7 0.15 150);')
      await builder.copy.read('text').should.equal('Copied')
      await auditBuilder()
    } finally {
      delete (navigator as { clipboard?: unknown }).clipboard
    }
  })
})
