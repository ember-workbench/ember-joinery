import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { HeadingPageHarness } from 'docs-app/tests/helpers/harnesses/acceptance/heading-page'
import { HeadingHarness, scrollIntoView, the } from '@ember-joinery/test-support'

/**
 * The Heading page's examples, where a reader sees them: inside the guide's page, whose own
 * headings come first. Their example tests render them on their own, where they start at h1.
 */
module('Acceptance | primitives/heading.md', function (hooks) {
  setupApplicationTest(hooks)

  test('the examples’ headings carry on from the page’s, which keeps its one h1', async function () {
    await visit('/primitives/heading.md')
    const page = new HeadingPageHarness()
    await waitUntil(() => page.previewOf('heading-demo'), { timeout: 15000 })
    // The demo renders once it is in view.
    await scrollIntoView(page.previewOf('heading-demo')!)

    // the demo, under Usage’s h2: top, nav, article, link, section, article, footer
    await the(HeadingHarness.findAll().map(heading => heading.level)).should.eql([
      3, 4, 4, 4, 5, 6, 5,
    ])
    // the custom heading, under its h2
    await page.read('levelsIn', 'heading-custom').should.eql([3, 4])
    // the page keeps one h1
    await page.read('h1Count').should.equal(1)
    await a11yAudit()
  })
})
