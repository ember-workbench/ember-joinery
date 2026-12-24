import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ButtonHarness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'
import SonnerDemo from 'docs-app/examples/sonner-demo'

module('Example | sonner-demo', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('the button shows a toast with a description and an Undo action', async function () {
    // The app renders its Toaster once, in its application template; a test renders its own.
    await render(
      <template>
        <SonnerDemo />
        <Toaster />
      </template>,
    )
    const button = new ButtonHarness()
    await button.read('label').should.equal('Show Toast')
    await button.read('variant').should.equal('outline')

    await button.click()
    const toaster = new ToasterHarness()
    const toast = toaster.toast()
    await toast.read('title').should.equal('Event has been created')
    await toast.read('description').should.equal('Sunday, December 03, 2023 at 9:00 AM')
    await toast.textOf('action').should.equal('Undo')
    await a11yAudit()

    await toast.clickAction()
    // Undo closes it
    await toaster.read('count').should.equal(0)
  })
})
