import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { click, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { setupFakeCamera } from '@ember-joinery/test-support'
import CaptureHeadless from 'docs-app/examples/capture-headless'

module('Example | capture-headless', function (hooks) {
  setupRenderingTest(hooks)
  const fake = setupFakeCamera(hooks)

  test('it opens the camera, takes a photo and turns the camera off', async function (assert) {
    await render(<template><CaptureHeadless /></template>)
    assert.dom('#capture-headless-state').hasText('idle')
    await click('button')
    assert.dom('#capture-headless-state').hasText('live')
    assert.dom('#capture-headless-video').exists()
    await click('button')
    await waitUntil(() => document.querySelector('#capture-headless-photo'), { timeout: 5000 })
    assert.dom('#capture-headless-photo').includesText('bytes')
    await a11yAudit()
    await click('button:last-of-type')
    assert.dom('#capture-headless-state').hasText('idle')
    assert.true(fake.allStopped)
  })
})
