import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import CommandRtl from 'docs-app/examples/command-rtl'
import { RtlCommand } from 'docs-app/tests/helpers/harnesses/examples/command-rtl'

module('Example | command-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CommandRtl /></DirectionProvider>
      </template>,
    )
    const command = new RtlCommand()
    await command.styleOf('element', 'direction').should.equal('rtl')
    await command.read('headings').should.eql(['اقتراحات', 'الإعدادات'])
    const icon = await command.boxOf('searchIcon')
    // the icon is on the right
    await the(icon.left > (await command.boxOf('input')).left).should.be.true()
    const profile = command.items[3]!
    const shortcut = await command.boxOf(command.shortcutOf(profile))
    const label = await command.boxOf(command.labelOf(profile))
    // the shortcut ends the item, on the left
    await the(shortcut.left < label.left).should.be.true()
    await command.press('ArrowDown')
    await command.read('selected').should.equal('البحث عن الرموز التعبيرية')
    await command.search('الإعدادات')
    await command.read('itemValues').should.eql(['الإعدادات ⌘S'])
    await a11yAudit()
  })
})
