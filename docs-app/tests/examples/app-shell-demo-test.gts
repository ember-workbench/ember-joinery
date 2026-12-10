import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import AppShellDemo from 'docs-app/examples/app-shell-demo'
import { Shop } from 'docs-app/tests/helpers/harnesses/examples/app-shell-demo'

module('Example | app-shell-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a header over a sidebar, the content and an aside', async function () {
    await render(<template><AppShellDemo /></template>)
    const shell = new Shop()
    await shell.read('layout').should.equal('default')
    await shell.textOf('header').should.include('Acme')
    await shell.notifications.read('label').should.equal('Notifications')
    await shell.attributeOf('sidebar', 'aria-label').should.equal('Main')
    // the current link is marked
    await shell.textOf('currentLink').should.equal('Home')
    await shell.textOf('heading').should.equal('Orders')
    await shell.textOf('aside').should.include('Activity')

    await shell.skipToMain()
    // the skip link goes to the content
    await shell.read('mainHasFocus').should.be.true()
    await a11yAudit()
  })
})
