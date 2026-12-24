import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, the } from '@ember-joinery/test-support'
import AvatarHeadless from 'docs-app/examples/avatar-headless'

module('Example | avatar-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('an image, a broken one with a delayed fallback, and the status yielded', async function () {
    // render() waits for the images, and for the fallback's 600ms delay.
    await render(<template><AvatarHeadless /></template>)
    const [github, broken, shadcn] = AvatarHarness.findAll()
    // headless: no size, no styles of its own
    await github!.read('size').should.be.null()
    await the(github!.isLoaded || github!.isError).should.be.true()
    await github!
      .read('label')
      .should.equal(github!.isLoaded ? 'GitHub profile picture of NullVoxPopuli' : 'NVP')

    // a broken URL fails
    await broken!.read('isError').should.be.true()
    await broken!.attributeOf('element', 'data-error').should.not.be.null()
    // shown after its delay
    await broken!.read('fallbackText').should.equal('NVP')

    // its own @src
    await shadcn!.read('label').should.equal(shadcn!.isLoaded ? '@shadcn' : 'CN')
    await a11yAudit()
  })
})
