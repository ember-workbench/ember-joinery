import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppLauncherHarness, the } from '@ember-joinery/test-support'
import AppLauncherDemo from 'docs-app/examples/app-launcher-demo'

module('Example | app-launcher-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('it shows two groups, and one app that is not available', async function () {
    await render(<template><AppLauncherDemo /></template>)
    const launcher = new AppLauncherHarness()

    await launcher.read('groups').should.eql([
      { title: 'Work', apps: ['Mail', 'Calendar'] },
      { title: 'Data', apps: ['Files', 'Reports'] },
    ])
    await launcher.read('available').should.eql(['Mail', 'Calendar', 'Files'])
    await the(launcher.descriptionOf('Reports')).should.equal('See the numbers of the month.')
    await a11yAudit()
  })
})
