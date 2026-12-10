import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CodeBlockPageHarness } from 'docs-app/tests/helpers/harnesses/acceptance/code-block'

/**
 * Code Block's RTL and Typeset examples put bare paragraphs, a heading and inline code beside
 * the block, which on ui.shadcn.com sit on Tailwind's preflight. The guide gives those two
 * examples, and no others, the share of it they rely on (examples.css), on the parity route and
 * in the frame alike, keyed on the stage's own `data-parity` or `data-example`.
 */
module('Acceptance | code block examples', function (hooks) {
  setupApplicationTest(hooks)

  test('on the parity route, the bare text starts from the reset a Tailwind app gives it', async function () {
    await visit('/parity/code-block-typeset')
    const page = new CodeBlockPageHarness()
    await waitUntil(() => page.heading)
    const heading = page.heading
    // no browser margin on the heading
    await page.styleOf(heading, 'margin-top').should.equal('0px')
    // the text weight, as preflight gives it
    await page.styleOf(heading, 'font-weight').should.equal('400')
    await page.styleOf('paragraph', 'margin-top').should.equal('0px')
    // inline code at the paragraph's size
    await page
      .styleOf('inlineCode', 'font-size')
      .should.equal(await page.styleOf('paragraph', 'font-size'))
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test("in the guide's frame, the stage names its example", async function () {
    await visit('/components/code-block.md')
    const page = new CodeBlockPageHarness()
    await waitUntil(() => page.headingIn('code-block-typeset'))
    const heading = page.headingIn('code-block-typeset')
    await page.styleOf(heading, 'margin-top').should.equal('0px')
    await page.styleOf(heading, 'font-weight').should.equal('400')
    await page.styleOf(page.paragraphIn('code-block-rtl'), 'margin-top').should.equal('0px')
    await a11yAudit()
  })
})
