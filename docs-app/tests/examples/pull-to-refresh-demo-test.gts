import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import PullToRefreshDemo from 'docs-app/examples/pull-to-refresh-demo'
import { Feed } from 'docs-app/tests/helpers/harnesses/examples/pull-to-refresh-demo'

module('Example | pull-to-refresh-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a pull gets a new message, and announces it', async function () {
    await render(<template><PullToRefreshDemo /></template>)
    const feed = new Feed()
    await feed.read('messages').should.have.length(3)
    await feed.refresh()
    await feed.read('isRefreshing').should.be.true()
    await feed.read('announcement').should.equal('Refreshing')
    await a11yAudit()
    await waitUntil(() => !feed.isRefreshing, { timeout: 3000 })
    await feed.read('announcement').should.equal('Updated')
    await feed.read('messages').should.have.length(4)
    await feed.textOf(feed.messages[0]!).should.equal('Message 4')
    await a11yAudit()
  })

  test('the Refresh button does the same, for a user with no touch screen', async function () {
    await render(<template><PullToRefreshDemo /></template>)
    const feed = new Feed()
    const button = feed.refreshButton
    await button.textOf().should.equal('Refresh')
    await button.click()
    await feed.read('isRefreshing').should.be.true()
    await button.read('isDisabled').should.be.true()
    await waitUntil(() => !feed.isRefreshing, { timeout: 3000 })
    await button.read('isDisabled').should.be.false()
    await feed.read('messages').should.have.length(4)
    await a11yAudit()
  })
})
