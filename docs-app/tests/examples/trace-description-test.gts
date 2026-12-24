import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { TraceHarness, the } from '@ember-joinery/test-support'
import TraceDescriptionDemo from 'docs-app/examples/trace-description'

module('Example | trace-description', function (hooks) {
  setupRenderingTest(hooks)

  test('a diff stat, a duration and a count after the titles', async function () {
    await render(<template><TraceDescriptionDemo /></template>)
    const [edit, test, search] = new TraceHarness().lines
    await edit!.read('description').should.equal('+48 −12')
    await test!.read('description').should.equal('14s')
    await search!.read('description').should.equal('8 results')
    // font-mono on the diff stat
    await the(
      (await edit!.styleOf(edit!.part('description'), 'font-family')).includes('mono'),
    ).should.be.true()
    await the(await edit!.styleOf(edit!.part('description'), 'flex-shrink')).should.equal('0')
    await a11yAudit()
  })
})
