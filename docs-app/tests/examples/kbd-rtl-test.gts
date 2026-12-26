import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { KbdGroupHarness, the } from '@ember-joinery/test-support'
import KbdRtl from 'docs-app/examples/kbd-rtl'

module('Example | kbd-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the keys run from the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><KbdRtl /></DirectionProvider>
      </template>,
    )
    const [modifiers, shortcut] = KbdGroupHarness.findAll()
    await modifiers!.read('keys').should.eql(['⌘', '⇧', '⌥', '⌃'])
    const [command, shift] = modifiers!.kbds
    // ⌘, the first, is on the right
    await the((await command!.boxOf()).left > (await shift!.boxOf()).left).should.be.true()
    const [ctrl, b] = shortcut!.kbds
    // Ctrl is on the right, B on the left
    await the((await ctrl!.boxOf()).left > (await b!.boxOf()).left).should.be.true()
    await a11yAudit()
  })
})
