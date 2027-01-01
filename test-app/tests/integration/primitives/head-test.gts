/* eslint-disable ember/template-no-forbidden-elements -- InHead puts a <meta> in the <head>. */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { InHead } from '@ember-joinery/primitives/head'
import { HeadHarness } from 'test-app/tests/helpers/harnesses/primitives/head'

class State {
  @tracked shown = false
  @tracked description = 'the first description'
}

module('Integration | primitives | head', function (hooks) {
  setupRenderingTest(hooks)

  test('renders its block into <head>, after what is there', async function () {
    const head = new HeadHarness()
    const before = head.lastInHead
    await render(
      <template>
        <p>The page</p>
        <InHead>
          <meta name="test-in-head" content="hello" />
        </InHead>
      </template>,
    )
    // (Not named `meta`: a local of that name would be what `<meta>` renders.)
    const tag = head.meta
    // the meta tag is in <head>
    await head.locate('meta').should.not.be.absent()
    // after what was there
    await the(tag?.previousElementSibling).should.equal(before)
    // nothing renders where InHead is
    await head.read('renderedMetas').should.equal(0)
    await a11yAudit()
  })

  test('takes its block out of <head> when it stops rendering', async function () {
    const state = new State()
    const head = new HeadHarness()
    await render(
      <template>
        {{#if state.shown}}
          <InHead>
            <meta name="test-in-head" content={{state.description}} />
          </InHead>
        {{/if}}
      </template>,
    )
    // not there before it renders
    await head.locate('meta').should.be.absent()

    state.shown = true
    await settled()
    await head.attributeOf('meta', 'content').should.equal('the first description')

    state.description = 'a second description'
    await settled()
    // it updates
    await head.attributeOf('meta', 'content').should.equal('a second description')

    state.shown = false
    await settled()
    // gone with the block
    await head.locate('meta').should.be.absent()
    await a11yAudit()
  })

  test('applies a stylesheet to the page while it renders', async function () {
    const state = new State()
    state.shown = true
    await render(
      <template>
        <p class="test-in-head-styled" data-test-styled>Styled from the head</p>
        {{#if state.shown}}
          <InHead>
            <style>
              .test-in-head-styled {
                letter-spacing: 3px;
              }
            </style>
          </InHead>
        {{/if}}
      </template>,
    )
    const paragraph = new FixtureHarness('styled')
    await paragraph.styleOf('element', 'letter-spacing').should.equal('3px')
    state.shown = false
    await settled()
    // and stops
    await paragraph.styleOf('element', 'letter-spacing').should.not.equal('3px')
    await a11yAudit()
  })
})
