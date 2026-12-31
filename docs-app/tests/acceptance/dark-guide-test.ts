import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { GuidePageHarness } from 'docs-app/tests/helpers/harnesses/acceptance/pages'
import { ParityHarness } from 'docs-app/tests/helpers/harnesses/acceptance/parity'

/** The other tests use the light colours (tests/index.html). A reader gets the dark guide. */
module('Acceptance | the dark guide', function (hooks) {
  setupApplicationTest(hooks)

  hooks.beforeEach(function () {
    document.documentElement.classList.replace('light', 'dark')
  })
  hooks.afterEach(function () {
    document.documentElement.classList.replace('dark', 'light')
  })

  for (const path of ['/components/card.md', '/getting-started/installation.md']) {
    test(`${path}: the page has enough contrast, and its previews start dark`, async function () {
      await visit(path)
      const guide = new GuidePageHarness()
      await waitUntil(() => guide.title, { timeout: 15000 })
      await guide.locate('title').should.not.be.absent()
      for (const example of guide.examples) {
        await waitUntil(() => guide.previewOf(example), { timeout: 15000 })
        await guide.classesOf(guide.previewOf(example)).should.include('dark')
      }
      await a11yAudit({ include: [['#ember-testing-container']], exclude: [['.example-preview']] })
    })
  }

  test('the light parity route gives the page its dark scheme back', async function () {
    await visit('/parity/introduction?theme=light')
    const parity = new ParityHarness()
    await parity.classesOf('page').should.include('light')
    await visit('/getting-started/introduction.md')
    await parity.classesOf('page').should.include('dark')
    await parity.classesOf('page').should.not.include('light')
  })
})
