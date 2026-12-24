import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { MarkerHarness, ToasterHarness, setupToaster, tab } from '@ember-joinery/test-support'
import MarkerLinkButton from 'docs-app/examples/marker-link-button'

module('Example | marker-link-button', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a marker that links, and one that is a button, both in the tab order', async function () {
    // The app renders its Toaster once, in its application template; a test renders its own.
    await render(
      <template>
        <MarkerLinkButton />
        <Toaster />
      </template>,
    )
    const [link, button] = MarkerHarness.findAll()

    await link!.read('isLink').should.be.true()
    await link!.read('href').should.equal('#links-and-buttons')
    // named by its text, not its icon
    await link!.read('label').should.equal('View the pull request')
    await link!.styleOf('element', 'text-decoration-line').should.equal('underline')

    await button!.read('isButton').should.be.true()
    await button!.read('label').should.equal('Revert this change')

    await tab()
    // Tab reaches the link
    await link!.read('isFocused').should.be.true()
    await tab()
    // and then the button
    await button!.read('isFocused').should.be.true()

    await button!.click()
    await new ToasterHarness().toast().read('title').should.equal('You clicked the revert button')
    await a11yAudit()
  })
})
