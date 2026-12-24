import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { setupToaster } from '@ember-joinery/test-support'
import ToastHeadless from 'docs-app/examples/toast-headless'
import { Example, HeadlessToaster } from 'docs-app/tests/helpers/harnesses/examples/toast-headless'

module('Example | toast-headless', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('its own Toaster shows the saving toast, then the outcome', async function () {
    await render(<template><ToastHeadless /></template>)
    await new Example().locate('save').click()

    const toaster = new HeadlessToaster()
    await toaster.read('label').should.equal('Saving alt+T')
    await toaster.read('positions').should.eql(['bottom-center'])
    const toast = toaster.toast()
    await toast.read('isLoading').should.be.true()
    await toast.read('title').should.equal('Saving…')

    await toaster.waitForToast('Saved')
    // the same toast, now the outcome
    await toast.read('type').should.equal('success')
    // sonner's own success icon
    await toaster.locate('successIcon').should.not.be.absent()
    await a11yAudit()
  })
})
