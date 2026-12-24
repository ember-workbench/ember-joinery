import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, IconHarness, the } from '@ember-joinery/test-support'
import BadgeLink from 'docs-app/examples/badge-link'

module('Example | badge-link', function (hooks) {
  setupRenderingTest(hooks)

  test('a link that looks like a badge, with an icon at its end', async function () {
    await render(<template><BadgeLink /></template>)
    const link = new BadgeHarness()
    await link.tagNameOf().should.equal('a')
    await link.read('isLink').should.be.true()
    await link.read('href').should.equal('#link')
    await link.read('text').should.equal('Open Link')
    await link.read('variant').should.equal('default')
    // the link and nothing else
    await the(getRootElement().textContent!.trim()).should.equal('Open Link')
    // styled as a badge
    await link.styleOf('element', 'display').should.equal('inline-flex')
    // the icon is at its end
    await link.styleOf('element', 'padding-right').should.equal('6px')

    await link.focus()
    // a link is in the tab order
    await link.read('isFocused').should.be.true()
    await link.find(IconHarness).read('isDecorative').should.be.true()
    await a11yAudit()
  })
})
