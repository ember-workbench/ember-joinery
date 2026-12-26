import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { InputGroupHarness, KbdHarness } from '@ember-joinery/test-support'
import InputGroupKbd from 'docs-app/examples/input-group-kbd'

module('Example | input-group-kbd', function (hooks) {
  setupRenderingTest(hooks)

  test('a search field with its shortcut at the end', async function () {
    await render(<template><InputGroupKbd /></template>)
    const search = new InputGroupHarness()
    const shortcut = search.find(KbdHarness)
    await shortcut.read('label').should.equal('⌘K')
    await search.read('addon', 'inline-end').should.equal(shortcut.element.parentElement!)
    // has-[>kbd]:me-[-0.15rem]: the key sits closer to the edge
    await search.styleOf(search.addon('inline-end'), 'margin-right').should.equal('-2.4px')
    await a11yAudit()
  })
})
