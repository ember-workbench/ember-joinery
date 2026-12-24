import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { hideOthers, inertOthers } from '@ember-joinery/primitives/hide-others'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** An attribute of the test's own element with `data-test-<id>`, or `null`. */
const attribute = (id: string, name: string) => fixture(id).attributeOf('element', name)

module('Integration | primitives | hide-others', function (hooks) {
  setupRenderingTest(hooks)

  test('hideOthers hides everything but the target, its ancestors and live regions', async function () {
    await render(
      <template>
        <header data-test-header>Header</header>
        <main data-test-main>
          <nav data-test-nav>Nav</nav>
          <section data-test-target>
            <p data-test-inside>Inside</p>
          </section>
        </main>
        <div aria-live="polite" data-test-live>Saved</div>
      </template>,
    )
    const undo = hideOthers(fixture('target').element)

    await attribute('header', 'aria-hidden').should.equal('true')
    await attribute('header', 'data-aria-hidden').should.equal('true')
    // siblings at every level
    await attribute('nav', 'aria-hidden').should.equal('true')
    // not its ancestors
    await attribute('main', 'aria-hidden').should.be.null()
    await attribute('target', 'aria-hidden').should.be.null()
    // nor what it holds
    await attribute('inside', 'aria-hidden').should.be.null()
    // a live region is heard
    await attribute('live', 'aria-hidden').should.be.null()
    const runner = document.getElementById('qunit')
    // up to <body>
    if (runner) await the(runner.getAttribute('aria-hidden')).should.equal('true')

    undo()
    await attribute('header', 'aria-hidden').should.be.null()
    await attribute('header', 'data-aria-hidden').should.be.null()
    await attribute('nav', 'aria-hidden').should.be.null()
    if (runner) await the(runner.getAttribute('aria-hidden')).should.be.null()
    await a11yAudit()
  })

  test('calls stack, and an element hidden before stays hidden', async function () {
    await render(
      <template>
        <div data-test-hidden aria-hidden="true">Hidden already</div>
        <div data-test-other>Other</div>
        <section data-test-a>A</section>
        <section data-test-b>B</section>
      </template>,
    )
    const first = hideOthers(fixture('a').element)
    const second = hideOthers([fixture('a').element, fixture('b').element])
    await attribute('other', 'aria-hidden').should.equal('true')

    first()
    // the second still hides it
    await attribute('other', 'aria-hidden').should.equal('true')
    await attribute('b', 'aria-hidden').should.be.null()
    second()
    await attribute('other', 'aria-hidden').should.be.null()
    // its own stays
    await attribute('hidden', 'aria-hidden').should.equal('true')
    second()
    // undoing twice does nothing
    await attribute('hidden', 'aria-hidden').should.equal('true')
    await a11yAudit()
  })

  test('inertOthers makes the rest inert, as a modal <dialog> does', async function () {
    await render(
      <template>
        <button type="button" data-test-outside>Outside</button>
        <div data-test-already inert>Inert already</div>
        <div aria-live="polite" data-test-live>Saved</div>
        <section data-test-target>
          <button type="button" data-test-inside>Inside</button>
        </section>
      </template>,
    )
    const undo = inertOthers([fixture('target').element, null])
    const outside = fixture('outside')

    await outside.attributeOf('element', 'inert').should.equal('')
    await outside.attributeOf('element', 'data-inert-ed').should.equal('true')
    outside.element.focus()
    // an inert element takes no focus
    await outside.isFocusedAt().should.be.false()
    await attribute('inside', 'inert').should.be.null()
    await attribute('live', 'inert').should.be.null()

    undo()
    await outside.attributeOf('element', 'inert').should.be.null()
    await outside.attributeOf('element', 'data-inert-ed').should.be.null()
    // its own stays
    await attribute('already', 'inert').should.equal('')
    outside.element.focus()
    await outside.isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('a parent limits what is hidden', async function () {
    await render(
      <template>
        <div data-test-outside>Outside</div>
        <div data-test-parent>
          <p data-test-sibling>Sibling</p>
          <p data-test-target>Target</p>
        </div>
      </template>,
    )
    const undo = hideOthers(fixture('target').element, { parent: fixture('parent').element })
    await attribute('sibling', 'aria-hidden').should.equal('true')
    // outside the parent: left
    await attribute('outside', 'aria-hidden').should.be.null()
    undo()
    await a11yAudit()
  })
})
