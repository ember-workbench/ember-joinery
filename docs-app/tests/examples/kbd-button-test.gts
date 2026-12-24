import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, KbdHarness, the } from '@ember-joinery/test-support'
import KbdButton from 'docs-app/examples/kbd-button'

module('Example | kbd-button', function (hooks) {
  setupRenderingTest(hooks)

  test('a button with its shortcut key at its end', async function () {
    await render(<template><KbdButton /></template>)
    const accept = new ButtonHarness()
    await accept.read('label').should.equal('Accept ⏎')
    await accept.read('variant').should.equal('outline')
    const key = accept.find(KbdHarness)
    await key.read('label').should.equal('⏎')
    const box = await accept.boxOf()
    // at the end
    await the((await key.boxOf()).left > box.left + box.width / 2).should.be.true()
    // has-data-[icon=inline-end]:pe-2, and the key nudged along with translate-x-0.5.
    await accept.styleOf('element', 'padding-right').should.equal('8px')
    // translate-x-0.5
    await the((await key.styleOf('element', 'translate')).startsWith('2px')).should.be.true()
    // a press on the key is a press on the button
    await key.styleOf('element', 'pointer-events').should.equal('none')
    await a11yAudit()
  })
})
