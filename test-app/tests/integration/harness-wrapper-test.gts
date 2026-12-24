import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { attributes, selectors, the } from '@ember-joinery/test-support'
import {
  PanelHarness,
  FrameHarness,
  BadgeHarness,
} from 'test-app/tests/helpers/harnesses/harness-wrapper'

module('Integration | harness | wrappers', function (hooks) {
  setupRenderingTest(hooks)

  test('a part inside a wrapper belongs to the component around the wrapper', async function () {
    await render(
      <template>
        <section data-test-jn="panel" aria-label="Panel">
          <div data-test-jn="frame" data-test-jn-wrapper>
            <div data-test-jn="frame" data-test-jn-wrapper data-test-jn-name="inner">
              <p data-test-jn-part="body">Body</p>
            </div>
            <span data-test-jn="badge"><span data-test-jn-part="label">New</span></span>
          </div>
        </section>
      </template>,
    )
    const panel = new PanelHarness()
    // through two wrappers
    await panel.textOf(panel.part('body')).should.equal('Body')
    // a component that isn’t a wrapper keeps its own
    await the(panel.queryPart('label')).should.be.null()

    const frame = panel.find(FrameHarness)
    // a wrapper is found as a component
    await frame.read('exists').should.be.true()
    // and has no parts of its own
    await the(frame.parts('body')).should.eql([])
    // it scopes the components inside it
    await frame.find(FrameHarness, 'inner').read('exists').should.be.true()
    const badge = frame.find(BadgeHarness)
    await badge.textOf(badge.part('label')).should.equal('New')
    await a11yAudit()
  })

  test('a wrapper can be a part itself', async function () {
    await render(
      <template>
        <section data-test-jn="panel" aria-label="Panel">
          <h2 data-test-jn="frame" data-test-jn-wrapper data-test-jn-part="title">
            Title
            <span data-test-jn-part="count">3</span>
          </h2>
        </section>
      </template>,
    )
    const panel = new PanelHarness()
    await panel.textOf(panel.part('title')).should.equal('Title 3')
    await panel.textOf(panel.part('count')).should.equal('3')
    await a11yAudit()
  })

  test('the attribute and its selector', async function () {
    await the(attributes.wrapper).should.equal('data-test-jn-wrapper')
    await the(selectors.wrapper()).should.equal('[data-test-jn-wrapper]')
    await render(
      <template>
        <p>Nothing to audit</p>
      </template>,
    )
    await a11yAudit()
  })
})
