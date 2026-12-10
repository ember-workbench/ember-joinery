import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import AppShellFullscreen from 'docs-app/examples/app-shell-fullscreen'
import { Photos } from 'docs-app/tests/helpers/harnesses/examples/app-shell-fullscreen'

module('Example | app-shell-fullscreen', function (hooks) {
  setupRenderingTest(hooks)

  test('only the content scrolls, under glass bars', async function () {
    await render(<template><AppShellFullscreen /></template>)
    const shell = new Photos()
    await shell.read('isFullscreen').should.be.true()
    await shell.attributeOf('element', 'data-jn-material').should.equal('glass')
    await shell.styleOf('main', 'overflow-y').should.equal('auto')
    // the photos overflow the content
    await shell.read('contentOverflows').should.be.true()
    for (const bar of [shell.header, shell.footer]) {
      await shell.classesOf(bar).should.include('jn-material')
      await shell.attributeOf(bar, 'data-scroll-edge').should.equal('soft')
      // the bar blurs what scrolls under it
      await shell.styleOf(bar, 'backdrop-filter', '::before').should.include('blur')
    }
    // the current tab is marked
    await shell.textOf('currentTab').should.equal('Home')
    await a11yAudit()
  })
})
