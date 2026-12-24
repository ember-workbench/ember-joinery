import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, EmptyHarness, IconHarness, the } from '@ember-joinery/test-support'
import EmptyBackground from 'docs-app/examples/empty-background'

module('Example | empty-background', function (hooks) {
  setupRenderingTest(hooks)

  test('a muted background, and a refresh button with an icon', async function () {
    await render(<template><EmptyBackground /></template>)
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('No Notifications')
    await empty
      .read('description')
      .should.equal("You're all caught up. New notifications will appear here.")
    // bg-muted/30
    await empty.styleOf('element', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // max-w-xs on the description
    await the(await empty.styleOf(empty.part('description'), 'max-width')).should.equal('320px')
    const refresh = empty.find(ButtonHarness)
    await refresh.read('label').should.equal('Refresh')
    await refresh.read('variant').should.equal('outline')
    await refresh.find(IconHarness).read('isDecorative').should.be.true()
    await a11yAudit()
  })
})
