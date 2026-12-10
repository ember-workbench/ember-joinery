import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TabsHarness, the } from '@ember-joinery/test-support'
import { CodeBlockHarness, setupClipboard } from '@ember-joinery/code-block/test-support'
import CodeBlockTabs from 'docs-app/examples/code-block-tabs'
import { FILES } from 'docs-app/tests/helpers/harnesses/examples/code-block-tabs'

module('Example | code-block-tabs', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  test('each tab shows its own file, highlighted and numbered, with its own copy button', async function () {
    await render(<template><CodeBlockTabs /></template>)
    const tabs = new TabsHarness()
    await tabs.read('tabValues').should.eql(['route', 'chat', 'env'])
    // the tabs show each file's name
    await the(tabs.tabValues.map(value => tabs.label(value))).should.eql([
      'route.ts',
      'chat.tsx',
      '.env.local',
    ])
    await tabs.read('selected').should.equal('route')
    // only the selected file renders
    await the(CodeBlockHarness.findAll()).should.have.length(1)

    for (const [value, [, title, firstLine]] of Object.entries(FILES)) {
      await tabs.select(value)
      await tabs.read('selected').should.equal(value)
      const block = new CodeBlockHarness({ within: tabs.panel! })
      // `${value}: its title`
      await block.read('title').should.equal(title)
      // `${value}: its code`
      await the(block.lines[0]!.text).should.equal(firstLine)
      // `${value}: numbered`
      await block.read('isNumbered').should.be.true()
      // `${value}: Shiki has coloured it`
      await block.read('isHighlighted').should.be.true()

      await block.copy()
      // `${value}: Copy copies this file`
      await the(clipboard.text).should.equal(block.code)
      await block.read('status').should.equal('Copied')
    }
    await a11yAudit()
  })

  test('the arrow keys move between the files', async function () {
    await render(<template><CodeBlockTabs /></template>)
    const tabs = new TabsHarness()
    await tabs.focus('route')
    await tabs.press('ArrowRight')
    await tabs.read('selected').should.equal('chat')
    await tabs.press('End')
    await tabs.read('selected').should.equal('env')
    await new CodeBlockHarness({ within: tabs.panel! }).read('title').should.equal('.env.local')
    await a11yAudit()
  })
})
