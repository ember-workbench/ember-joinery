import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  SheetHarness,
  TraceCollapsibleHarness,
  TraceHarness,
  the,
} from '@ember-joinery/test-support'
import { CodeBlockHarness } from '@ember-joinery/code-block/test-support'
import TraceCommit from 'docs-app/examples/trace-commit'

module('Example | trace-commit', function (hooks) {
  setupRenderingTest(hooks)

  test('a commit row with a line for each file, each opening its diff', async function () {
    await render(<template><TraceCommit /></template>)
    const commit = new TraceCollapsibleHarness()
    await commit.line.read('title').should.equal('Committed a1b2c3: Fix the login redirect')
    const files = commit.find(TraceHarness)
    await files
      .read('titles')
      .should.eql(['Edited app/login/page.tsx', 'Added lib/auth/redirect.ts'])
    await the(files.lines.map(line => line.description)).should.eql(['+2 −2', '+7 −0'])
    for (const line of files.lines) {
      const trigger = line.control!
      // each file's sheet trigger is the row
      await line.styleOf(trigger, 'display').should.equal('flex')
      // as wide as its line
      const triggerBox = await line.boxOf(trigger)
      await the(triggerBox.width).should.equal((await line.boxOf()).width)
    }
    await files.lines[1]!.click()
    const [, added] = SheetHarness.findAll()
    await added!.read('isOpen').should.be.true()
    await added!.read('label').should.equal('lib/auth/redirect.ts')
    const diff = added!.find(CodeBlockHarness)
    // every line after the hunk is added
    await diff.read('addedLines').should.have.length(7)
    await diff.read('removedLines').should.have.length(0)
    // the hunk header, whole
    await the(diff.code.startsWith('@@ -0,0 +1,7 @@')).should.be.true()
    await a11yAudit()
  })
})
