import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import SplitViewThreeColumn from 'docs-app/examples/split-view-three-column'
import { Mail } from 'docs-app/tests/helpers/harnesses/examples/split-view-three-column'

module('Example | split-view-three-column', function (hooks) {
  setupRenderingTest(hooks)

  test('wide: mailboxes, messages and a message; the toggle hides the mailboxes', async function () {
    await render(
      <template>
        <div style="width: 1100px"><SplitViewThreeColumn /></div>
      </template>,
    )
    const view = new Mail()

    await view.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    await view.classesOf('sidebar').should.include('jn-material')
    await view.textOf('detail').should.include('Launch plan')
    await view.openMessage('Invoice 1042')
    await view.textOf('detail').should.include('Invoice 1042')
    await view.toggleSidebar()
    await view.read('visibility').should.equal('double-column')
    await view.read('columnNames').should.eql(['content', 'detail'])
    await a11yAudit()
  })

  test('narrow: a column at a time, from the mailboxes to a message and back', async function () {
    await render(
      <template>
        <div style="width: 400px"><SplitViewThreeColumn /></div>
      </template>,
    )
    const view = new Mail()

    await view.read('isCompact').should.be.true()
    await view.read('columnNames').should.eql(['sidebar'])
    await view.mailbox('Sent').click()
    await view.read('columnNames').should.eql(['content'])
    await view.textOf('content').should.include('Sent')
    await view.openMessage('Lunch on Friday')
    await view.read('columnNames').should.eql(['detail'])
    await view.textOf('detail').should.include('Lunch on Friday')
    await view.back()
    await view.read('compactColumn').should.equal('content')
    await a11yAudit()
  })
})
