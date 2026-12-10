import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentURL, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { GuidePageHarness } from 'docs-app/tests/helpers/harnesses/acceptance/pages'

/**
 * Every guide page, as `<section>/<page>.md`, straight from docs-app/app/templates: a new page
 * is tested as soon as it exists, with no list to edit.
 */
const PAGES = Object.keys(
  import.meta.glob('../../app/templates/**/*.md', { query: '?raw', import: 'default' }),
)
  .map(path => path.replace('../../app/templates/', ''))
  .sort()

/**
 * The axe rules a page turns off, each with its reason. A page belongs here only when what it
 * shows can't meet the rule; every other rule still runs on it.
 */
const AUDIT_EXCEPTIONS: Record<string, { rules: Record<string, { enabled: false }> }> = {
  // Typography's specimens are real headings, h1 to h4, each under its own section's h2, as on
  // ui.shadcn.com: a specimen resets the outline, so the h4 comes right after an h2.
  'components/typography.md': { rules: { 'heading-order': { enabled: false } } },
}

/**
 * Where upstream's own colours fall short of the 4.5:1 WCAG AA asks of small text, in its light
 * themes, and Joinery keeps them, the component lists those elements in
 * `upstream-contrast/<component>.ts`, with its reason (its page's Accessibility notes say so
 * too, and how an app can darken them): one file each, so components land side by side. A
 * page's colour-contrast audit leaves those elements out, and every other rule runs on them.
 */
const UPSTREAM_CONTRAST = Object.values(
  import.meta.glob<string[]>('./upstream-contrast/*.ts', { eager: true, import: 'default' }),
).flat()
const CONTRAST_BUT_UPSTREAM = {
  include: [['#ember-testing-container']],
  exclude: UPSTREAM_CONTRAST.map(selector => [selector]),
}

/**
 * The axe rules that judge a page as a whole, which a page of examples can fail though each
 * example is fine on its own (its test audits it alone):
 *
 * - `landmark-unique`: upstream's examples name their landmarks as upstream's components do, so
 *   every Breadcrumb is a nav called `breadcrumb`, every Pagination one called `pagination`, and
 *   a page that shows several has several of the same.
 * - `heading-order` wants each heading at most one level below the one before it, but an
 *   example's headings are a component's, as an app would use it: an accordion's items are
 *   `<h3>`s, as upstream's, and the first example sits right under the page's `<h1>`, as on
 *   ui.shadcn.com.
 *
 * So the page's audit runs these rules over the guide's own content, leaving the examples'
 * previews out.
 */
const PAGE_RULES = ['heading-order', 'landmark-unique']
const GUIDE_CONTENT = {
  include: [['#ember-testing-container']],
  exclude: [['.example-preview']],
}

/**
 * The page's first audit runs every rule over all of it but the page's own exceptions, the
 * page rules above and `color-contrast`, which the audits after it run over their own share of
 * the page. A page's own exceptions apply to all three.
 */
const SCOPED_RULES = Object.fromEntries(
  ['color-contrast', ...PAGE_RULES].map(rule => [rule, { enabled: false as const }]),
)

module('Acceptance | guide pages', function (hooks) {
  setupApplicationTest(hooks)

  test('every section of the plan has pages', async function () {
    const sections = new Set(PAGES.map(page => page.split('/')[0]))
    for (const section of [
      'getting-started',
      'accessibility',
      'internationalization',
      'components',
      'primitives',
      'charts',
      'blocks',
      'shells',
      'formwright',
      'reference',
    ]) {
      // section
      await the(sections.has(section)).should.be.true()
    }
  })

  for (const page of PAGES) {
    test(`${page} renders`, async function () {
      await visit(`/${page}`)
      const guide = new GuidePageHarness()
      await waitUntil(() => guide.title ?? guide.errorMessage, { timeout: 15000 })
      // page error: the page shows no error
      await the(guide.error ?? '').should.equal('')
      // the page has its h1
      await guide.locate('title').should.not.be.absent()
      // Every section heading links to itself, so it can be shared.
      for (const heading of guide.sectionHeadings) {
        await guide.attributeOf(guide.anchorOf(heading), 'href').should.equal(`#${heading.id}`)
      }
      // Every <Example> on the page found its file and rendered it: a block, in its own frame.
      // The audits below don't enter a block's frame; its example's own test audits it.
      for (const example of guide.examples) {
        await waitUntil(() => !guide.isLoading(example), { timeout: 15000 })
        await waitUntil(() => guide.previewOf(example), { timeout: 15000 })
        // the example rendered
        await guide.locate(guide.previewOf(example)).should.not.be.absent()
      }
      const exceptions = AUDIT_EXCEPTIONS[page]?.rules ?? {}
      await a11yAudit({ rules: { ...exceptions, ...SCOPED_RULES } })
      if (!exceptions['color-contrast'])
        await a11yAudit(CONTRAST_BUT_UPSTREAM, { runOnly: ['color-contrast'] })
      await a11yAudit(GUIDE_CONTENT, { runOnly: PAGE_RULES.filter(rule => !exceptions[rule]) })
    })
  }

  test('the sidebar lists the sections and pages in order', async function () {
    await visit('/getting-started/introduction.md')
    const page = new GuidePageHarness()
    await waitUntil(() => page.title, { timeout: 15000 })
    // the sections, in the plan’s order
    await the(page.sidebarSections.slice(0, 11)).should.eql([
      'Getting Started',
      'Accessibility',
      'Internationalization',
      'Components',
      'Primitives',
      'Charts',
      'Blocks',
      'Shells',
      'Formwright',
      'Auth',
      'Reference',
    ])
    await page.textOf('activeSidebarLink').should.equal('Introduction')
  })

  // Pages that moved keep their old addresses: READMEs on npm and other guides link to them.
  for (const [from, to, heading] of [
    ['/getting-started/accessibility.md', '/accessibility/index.md', 'Accessibility'],
    ['/getting-started/i18n.md', '/internationalization/index.md', 'Internationalization'],
    ['/getting-started/rtl.md', '/internationalization/rtl.md', 'RTL'],
  ] as const) {
    test(`${from} goes to ${to}`, async function () {
      await visit(from)
      const page = new GuidePageHarness()
      await waitUntil(() => page.title, { timeout: 15000 })
      await the(currentURL()).should.equal(to)
      await page.textOf('title').should.equal(heading)
    })
  }

  test('the guide starts at the introduction', async function () {
    await visit('/')
    const page = new GuidePageHarness()
    await waitUntil(() => page.title, { timeout: 15000 })
    await page.textOf('title').should.equal('Introduction')
  })
})
