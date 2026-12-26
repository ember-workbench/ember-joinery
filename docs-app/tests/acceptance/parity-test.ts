import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { currentRouteName, visit, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { ParityHarness } from 'docs-app/tests/helpers/harnesses/acceptance/parity'
import { exampleNames } from 'docs-app/examples/index'

module('Acceptance | parity route', function (hooks) {
  setupApplicationTest(hooks)

  test('renders one example with no frame and no guide around it', async function () {
    await visit('/parity/introduction')
    const parity = new ParityHarness()
    await the(currentRouteName()).should.equal('parity')
    await parity.locate(parity.stageOf('introduction')).should.not.be.absent()
    await parity.textOf('firstButton').should.equal('Bold')
    // no example frame
    await parity.locate('exampleFrame').should.be.absent()
    // no guide header
    await parity.locate('header').should.be.absent()
    // no sidebar
    await parity.locate('sidebar').should.be.absent()
    await parity.attributeOf('stage', 'data-align').should.equal('center')
    await parity.attributeOf('stage', 'dir').should.equal('ltr')
    // Light unless asked otherwise, whatever the browser prefers.
    await parity.classesOf('page').should.include('light')
    await parity.classesOf('page').should.not.include('dark')
    await parity.styleOf('page', 'color-scheme').should.equal('light')
    // The stage starts the text styles over, as upstream's preview does.
    await parity.styleOf('stage', 'line-height').should.equal('24px')
    // The guide's box-sizing reset stops at the stage, so the example sizes as in an app
    // without Tailwind; the stage itself fits the viewport.
    await parity.read('boxSizingInStage').should.equal('content-box')
    await parity.styleOf('stage', 'box-sizing').should.equal('border-box')
    // Parity pages are screenshots, not documents: the audit skips the page-level rules.
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('material and block show a shell as an app does: as glass, on the whole page', async function () {
    await visit('/parity/app-shell-fullscreen?material=glass&block=true')
    const parity = new ParityHarness()
    const stage = parity.stage!
    await parity.attributeOf(stage, 'data-jn-material').should.equal('glass')
    await parity.attributeOf(stage, 'data-block').should.equal('true')
    // the page is the example's
    await parity.styleOf(stage, 'padding').should.equal('0px')
    // the shell fills it
    await the(stage.firstElementChild!.getBoundingClientRect().width).should.equal(
      (await parity.boxOf(stage)).width,
    )

    await visit('/parity/app-shell-fullscreen')
    await parity.attributeOf('stage', 'data-jn-material').should.be.null()
    await parity.attributeOf('stage', 'data-block').should.be.null()
  })

  test('theme, dir and align set the page up as the comparison asks', async function () {
    await visit('/parity/introduction?theme=dark&dir=rtl&align=start')
    const parity = new ParityHarness()
    await parity.classesOf('page').should.include('dark')
    await parity.classesOf('page').should.not.include('light')
    await parity.styleOf('page', 'color-scheme').should.equal('dark')
    await parity.attributeOf('stage', 'dir').should.equal('rtl')
    await parity.attributeOf('stage', 'data-align').should.equal('start')

    await visit('/parity/introduction?theme=light')
    await parity.classesOf('page').should.include('light')
    await parity.classesOf('page').should.not.include('dark')
    await parity.styleOf('page', 'color-scheme').should.equal('light')

    await visit('/getting-started/introduction.md')
    // leaving the route gives the page the scheme it had: light in the tests (tests/index.html)
    await parity.classesOf('page').should.not.include('dark')
    await parity.classesOf('page').should.include('light')
    await parity.attributeOf('page', 'style').should.not.include('color-scheme')
  })

  test('style and base pick the style and base colour the example shows in', async function () {
    await visit('/parity/button-default')
    const parity = new ParityHarness()
    // Nova by default
    await parity.attributeOf('stage', 'data-style').should.equal('nova')
    const neutral = await parity.styleOf('button', 'background-color')
    // Nova's h-8
    await parity.styleOf('button', 'height').should.equal('32px')
    await parity.styleOf('button', 'border-top-left-radius').should.equal('10px')

    await visit('/parity/button-default?style=lyra')
    await parity.attributeOf('stage', 'data-style').should.equal('lyra')
    // Lyra's square corners, and none of Nova's rules
    await parity.styleOf('button', 'border-top-left-radius').should.equal('0px')

    await visit('/parity/button-default?base=mauve')
    await parity.attributeOf('stage', 'data-style').should.equal('nova')
    const mauve = await parity.styleOf('button', 'background-color')
    // mauve tokens
    await the(mauve).should.not.equal(neutral)

    await visit('/parity/button-default?base=mauve&theme=dark')
    await parity.classesOf('stage').should.include('dark')
    // mauve's dark tokens
    await parity.styleOf('button', 'background-color').should.not.equal(mauve)

    // A new style is a new stage (see the controller's stageKey); the page stays dark.
    await visit('/parity/button-default?base=mauve&theme=dark&style=nova')
    await visit('/parity/button-default?base=mauve&theme=dark&style=lyra')
    await parity.attributeOf('stage', 'data-style').should.equal('lyra')
    await parity.classesOf('stage').should.include('dark')
    await parity.styleOf('button', 'border-top-left-radius').should.equal('0px')
    await parity.classesOf('page').should.include('dark')
    await parity.classesOf('page').should.not.include('light')
    await parity.styleOf('page', 'color-scheme').should.equal('dark')
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('fullWidth stretches the example across the stage, so a chart in it has room', async function () {
    await visit('/parity/chart-line-interactive')
    const parity = new ParityHarness()
    await parity.attributeOf('stage', 'data-full-width').should.be.null()
    // centred, the card shrinks to its content and the chart to nothing
    await parity.locate('chartSurface').should.be.absent()

    await visit('/parity/chart-line-interactive?fullWidth=true')
    await parity.attributeOf('stage', 'data-full-width').should.equal('true')
    const card = parity.card!
    const padding = parseFloat(await parity.styleOf('stage', 'padding-left')) * 2
    // the stage less its padding
    await the(card.offsetWidth).should.equal(parity.stage!.clientWidth - padding)
    // The stage stays (only ?style= renders a new one), so the chart already observes its
    // container, and settled() waits for a resize observer's first entry only: the entry for
    // the new width comes a frame or so later.
    await waitUntil(() => parity.chartSurface)
    // and the chart draws
    await parity.locate('chartSurface').should.not.be.absent()
    await a11yAudit({ rules: { region: { enabled: false } } })
  })

  test('an unknown example says so', async function () {
    await visit('/parity/no-such-example')
    const parity = new ParityHarness()
    await parity.locate(parity.missing('no-such-example')).should.not.be.absent()
    await parity.locate('stage').should.be.absent()
  })

  test('every example renders on its own', async function () {
    const parity = new ParityHarness()
    for (const name of exampleNames()) {
      await visit(`/parity/${name}`)
      // the example renders
      await parity.locate(parity.stageOf(name)).should.not.be.absent()
    }
  })
})
