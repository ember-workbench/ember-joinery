import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CommandHarness } from '@ember-joinery/test-support'
import CommandHeadless from 'docs-app/examples/command-headless'
import { ExamplePage } from 'docs-app/tests/helpers/harnesses/examples/command-headless'

module('Example | command-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a search box over the pages: keywords match, and the count is announced', async function () {
    await render(<template><CommandHeadless /></template>)
    const docs = new CommandHarness()
    await docs.attributeOf('input', 'aria-labelledby').should.equal(docs.part('label').id)
    await docs.read('status').should.equal('4 results')
    await a11yAudit()

    await docs.search('window')
    // its keywords find it
    await docs.read('itemValues').should.eql(['Dialog'])
    await docs.read('status').should.equal('1 result')
    await docs.press('Enter')
    await new ExamplePage().textOf('opened').should.equal('Dialog')

    await docs.search('zzz')
    await docs.textOf('empty').should.equal('Nothing matches.')
    await docs.read('status').should.equal('0 results')
    await a11yAudit()
  })
})
