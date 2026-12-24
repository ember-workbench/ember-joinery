import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ButtonHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import SonnerTypes from 'docs-app/examples/sonner-types'

module('Example | sonner-types', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a button for each type of toast', async function () {
    await render(
      <template>
        <SonnerTypes />
        <Toaster />
      </template>,
    )
    const buttons = ButtonHarness.findAll()
    await the(buttons.map(button => button.label)).should.eql([
      'Default',
      'Success',
      'Info',
      'Warning',
      'Error',
      'Promise',
    ])
    for (const button of buttons.slice(0, 5)) await button.click()

    const toaster = new ToasterHarness()
    // newest first
    await the(toaster.toasts.map(toast => [toast.type, toast.title])).should.eql([
      ['error', 'Event has not been created'],
      ['warning', 'Event start time cannot be earlier than 8am'],
      ['info', 'Be at the area 10 minutes before the event time'],
      ['success', 'Event has been created'],
      [null, 'Event has been created'],
    ])
    // each type has its icon
    await the(Boolean(toaster.toast().icon)).should.be.true()
    await a11yAudit()
  })

  test('the promise toast loads for two seconds, then says the event was created', async function () {
    await render(
      <template>
        <SonnerTypes />
        <Toaster />
      </template>,
    )
    await new ButtonHarness({ index: 5 }).click()
    const toaster = new ToasterHarness()
    const toast = toaster.toast()
    await toast.read('isLoading').should.be.true()
    await toast.read('title').should.equal('Loading...')
    await a11yAudit()

    await toaster.waitForToast('Event has been created')
    // the same toast, now a success
    await toast.read('type').should.equal('success')
    await toaster.read('count').should.equal(1)
  })
})
