import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ExternalLink } from '@ember-joinery/primitives/external-link'
import { ExternalLinkHarness, LinkHarness } from '@ember-joinery/test-support'

module('Integration | primitives | external-link', function (hooks) {
  setupRenderingTest(hooks)

  test('it opens a new tab, and tells the page it opens nothing about this one', async function () {
    await render(
      <template>
        <ExternalLink @name="mdn" href="https://developer.mozilla.org" class="ref">
          MDN
          <span aria-hidden="true">↗</span>
        </ExternalLink>
      </template>,
    )
    const mdn = new ExternalLinkHarness('mdn')
    await mdn.tagNameOf().should.equal('a')
    await mdn.classesOf().should.include('ref')
    await mdn.read('href').should.equal('https://developer.mozilla.org')
    await mdn.read('opensInNewTab').should.be.true()
    await mdn.read('isIsolated').should.be.true()
    await mdn.attributeOf('element', 'rel').should.equal('noreferrer noopener')
    await mdn.read('text').should.equal('MDN ↗')
    // an external link is never the current page
    await mdn.read('isCurrent').should.be.false()
    // a LinkHarness drives it too
    await new LinkHarness('mdn').read('exists').should.be.true()
    await a11yAudit()
  })

  test('without an href, its href says so', async function () {
    await render(
      <template>
        <ExternalLink>Nowhere</ExternalLink>
      </template>,
    )
    await new ExternalLinkHarness().read('href').should.equal('##missing##')
    await a11yAudit()
  })

  test('its attributes win', async function () {
    await render(
      <template>
        <ExternalLink href="https://example.com" target="_self" rel="noopener">Here</ExternalLink>
      </template>,
    )
    const link = new ExternalLinkHarness()
    await link.read('opensInNewTab').should.be.false()
    await link.read('isIsolated').should.be.false()
    await a11yAudit()
  })
})
