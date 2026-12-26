import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { KbdGroupHarness } from '@ember-joinery/test-support'
import KbdDemo from 'docs-app/examples/kbd-demo'

module('Example | kbd-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the modifier keys, and a shortcut with a plus between its keys', async function () {
    await render(<template><KbdDemo /></template>)
    const [modifiers, shortcut] = KbdGroupHarness.findAll()
    await modifiers!.read('keys').should.eql(['⌘', '⇧', '⌥', '⌃'])
    await shortcut!.read('keys').should.eql(['Ctrl', 'B'])
    await shortcut!.read('label').should.equal('Ctrl + B')
    for (const kbd of modifiers!.kbds) {
      // styled: h-5
      await kbd.styleOf('element', 'height').should.equal('20px')
    }
    await a11yAudit()
  })
})
