import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, StatusBar } from '@ember-joinery/ember'
import {
  StatusBarHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'
import { Bar } from 'test-app/tests/helpers/harnesses/components/status-bar'

/** The test's reference paragraph, which has the muted colour. It is beside the bar. */
const reference = () => new FixtureHarness('reference')

module('Integration | components | status-bar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a footer with its parts and items', async function () {
    await render(
      <template>
        <StatusBar @name="status" as |bar|>
          <bar.Leading>
            <bar.Item>main</bar.Item>
            <bar.Item @live={{true}}>Saved</bar.Item>
          </bar.Leading>
          <bar.Center><bar.Item>12 items</bar.Item></bar.Center>
          <bar.Trailing><bar.Item>UTF-8</bar.Item></bar.Trailing>
        </StatusBar>
      </template>,
    )
    const bar = new StatusBarHarness('status')
    await bar.tagNameOf().should.equal('footer')
    await bar.classesOf().should.include('jn-material')
    await bar.attributeOf('element', 'data-jn-status-bar').should.not.be.null()
    await bar.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await bar.attributeOf('element', 'data-slot').should.be.null()
    await bar.attributeOf('element', 'data-material').should.equal('bar')
    await bar.attributeOf('element', 'data-scroll-edge').should.equal('hard')
    await bar.attributeOf('element', 'data-scroll-edge-side').should.equal('top')
    await bar.read('items').should.eql(['main', 'Saved', '12 items', 'UTF-8'])
    await bar.read('liveText').should.equal('Saved')
    await bar.attributeOf('leading', 'data-jn-status-bar-leading').should.not.be.null()
    await bar.attributeOf('center', 'data-jn-status-bar-center').should.not.be.null()
    await bar.attributeOf('trailing', 'data-jn-status-bar-trailing').should.not.be.null()

    const [plain, live] = bar.itemElements
    await bar.attributeOf(plain!, 'role').should.be.null()
    // a polite live region
    await bar.attributeOf(live!, 'role').should.equal('status')

    // the style sheet lays it out
    await bar.styleOf('element', 'display').should.equal('flex')
    // 1.5rem
    await bar.styleOf('element', 'height').should.equal('24px')
    await bar.styleOf('element', 'font-size').should.equal('12px')
    // its edge is its top
    await bar.styleOf('element', 'border-top-width').should.equal('1px')
    await bar.styleOf('element', 'border-bottom-width').should.equal('0px')
    const root = await bar.boxOf()
    const leading = await bar.boxOf('leading')
    const center = await bar.boxOf('center')
    const trailing = await bar.boxOf('trailing')
    // leading, then the centre
    await the(leading.right <= center.left + 1).should.be.true()
    // then trailing
    await the(center.right <= trailing.left + 1).should.be.true()
    // which is at the end
    await the(root.right - trailing.right < 20).should.be.true()
    await a11yAudit()
  })

  test('it has no live text without a live item, and its text is muted', async function () {
    await render(
      <template>
        <p data-test-reference style="color: var(--muted-foreground)">Reference</p>
        <StatusBar as |bar|>
          <bar.Item>Ready</bar.Item>
        </StatusBar>
      </template>,
    )
    const bar = new StatusBarHarness()
    await bar.read('liveText').should.equal('')
    await bar.read('items').should.eql(['Ready'])
    await bar.read('leading').should.be.null()
    await bar
      .styleOf('element', 'color')
      .should.equal(await reference().styleOf('element', 'color'))
    await a11yAudit()
  })

  test('it keeps clear of the bottom safe area', async function () {
    await render(
      <template>
        <div style="--jn-safe-bottom: 20px">
          <StatusBar as |bar|>
            <bar.Item>Ready</bar.Item>
          </StatusBar>
        </div>
      </template>,
    )
    const bar = new StatusBarHarness()
    await bar.styleOf('element', 'padding-bottom').should.equal('20px')
    await bar.styleOf('element', 'height').should.equal('44px')
    await a11yAudit()
  })

  test('Tab reaches a control in it', async function () {
    await render(
      <template>
        <StatusBar as |bar|>
          <bar.Trailing><Button @variant="ghost" @size="xs">Problems</Button></bar.Trailing>
        </StatusBar>
      </template>,
    )
    await tab()
    await new Bar().trailingButton.isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('right to left, leading is on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <StatusBar as |bar|>
            <bar.Leading><bar.Item>جاهز</bar.Item></bar.Leading>
            <bar.Trailing><bar.Item>سطر ١</bar.Item></bar.Trailing>
          </StatusBar>
        </DirectionProvider>
      </template>,
    )
    const bar = new StatusBarHarness()
    const leading = await bar.boxOf('leading')
    const trailing = await bar.boxOf('trailing')
    await the(leading.left >= trailing.right - 1).should.be.true()
    await a11yAudit()
  })

  test('right to left, the left safe area stays on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="--jn-safe-left: 40px; --jn-safe-right: 0px">
            <StatusBar as |bar|>
              <bar.Item>جاهز</bar.Item>
            </StatusBar>
          </div>
        </DirectionProvider>
      </template>,
    )
    const bar = new StatusBarHarness()
    await bar.styleOf('element', 'padding-left').should.equal('52px')
    await bar.styleOf('element', 'padding-right').should.equal('12px')
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function () {
      await render(
        <template>
          <StatusBar as |bar|>
            <bar.Item @live={{true}}>⟦saved⟧</bar.Item>
          </StatusBar>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
