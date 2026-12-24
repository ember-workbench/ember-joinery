import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TypographyPageHarness } from 'docs-app/tests/helpers/harnesses/acceptance/typography'

/**
 * Typography's examples are bare elements styled with utilities, which on ui.shadcn.com sit on
 * Tailwind's preflight. The guide gives them, and only them, the share of it they rely on
 * (examples.css), in the frame and on the parity route alike.
 */
module('Acceptance | typography examples', function (hooks) {
  setupApplicationTest(hooks)

  test('on the parity route, they start from the reset a Tailwind app gives them', async function () {
    const page = new TypographyPageHarness()
    await visit('/parity/typography-list')
    // no browser indent, only the class's
    await page.styleOf('list', 'padding-left').should.equal('0px')
    // ml-6
    await page.styleOf('list', 'margin-left').should.equal('24px')
    // list-disc puts the bullets back
    await page.styleOf('list', 'list-style-type').should.equal('disc')

    await visit('/parity/typography-h2')
    // no browser margin
    await page.styleOf('heading', 'margin-bottom').should.equal('0px')
    // border-b
    await page.styleOf('heading', 'border-bottom-width').should.equal('1px')
    // in --border
    await page.styleOf('heading', 'border-bottom-color').should.equal(page.borderColour)

    await visit('/parity/typography-table')
    await page.styleOf('table', 'border-collapse').should.equal('collapse')
    await page.styleOf('headerCell', 'border-top-color').should.equal(page.borderColour)
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('other examples get no reset: Joinery parts bring their own', async function () {
    await visit('/parity/alert-demo')
    const page = new TypographyPageHarness()
    // a bare <p> keeps its margin
    await page.read('bareParagraphMargin').should.not.equal('0px')
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test("in the guide's frame, the stage names its example", async function () {
    await visit('/components/typography.md')
    const page = new TypographyPageHarness()
    await waitUntil(() => page.listIn('typography-list'))
    const list = page.listIn('typography-list')
    await page.styleOf(list, 'padding-left').should.equal('0px')
    await page.styleOf(list, 'margin-left').should.equal('24px')
    await page
      .textOf(page.titleIn('typography-h1'))
      .should.equal('Taxing Laughter: The Joke Tax Chronicles')
    // The specimens are real headings, so the h4 follows its section's h2 (see pages-test.ts).
    await a11yAudit({ rules: { 'heading-order': { enabled: false } } })
  })
})
