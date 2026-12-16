import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import SystemRailStatus from 'docs-app/examples/system-rail-status'
import { RailStatus } from 'docs-app/tests/helpers/harnesses/examples/system-rail-status'

module('Example | system-rail-status', function (hooks) {
  setupRenderingTest(hooks)

  test('a desktop window has no system rail', async function () {
    await render(<template><SystemRailStatus /></template>)
    await new RailStatus().textOf('status').should.equal('This screen has no system rail.')
    await a11yAudit()
  })
})
