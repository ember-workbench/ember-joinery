import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  NavigationBarHarness,
  NavigationStackHarness,
} from '@ember-joinery/test-support'
import NavigationStackDemo from 'docs-app/examples/navigation-stack-demo'

module('Example | navigation-stack-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a contact pushes a screen, and the back button pops it', async function () {
    await render(<template><NavigationStackDemo /></template>)
    const stack = new NavigationStackHarness('contacts')
    const bar = new NavigationBarHarness()

    await stack.read('depth').should.equal(0)
    await stack.read('canGoBack').should.be.false()
    // no back button on the first screen
    await stack.read('backButton').should.be.null()
    await bar.read('title').should.equal('Contacts')

    await new ButtonHarness('Grace Hopper').click()
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('push')
    await bar.read('title').should.equal('Grace Hopper')
    await stack.read('backLabel').should.equal('Contacts')

    await new ButtonHarness('edit').click()
    await stack.read('depth').should.equal(2)
    await bar.read('title').should.equal('Edit')
    await stack.read('backLabel').should.equal('Grace Hopper')

    await stack.back()
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('pop')
    await stack.back()
    await stack.read('depth').should.equal(0)
    await bar.read('title').should.equal('Contacts')
    await a11yAudit()
  })
})
