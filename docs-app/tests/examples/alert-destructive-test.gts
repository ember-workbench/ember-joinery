import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertHarness } from '@ember-joinery/test-support'
import AlertDestructive from 'docs-app/examples/alert-destructive'

/** The alert, and the colour that `--destructive` gives inside it. */
class DestructiveAlert extends AlertHarness {
  get destructiveColor(): string {
    const probe = document.createElement('span')
    probe.style.color = 'var(--destructive)'
    this.element.append(probe)
    const color = getComputedStyle(probe).color
    probe.remove()
    return color
  }
}

module('Example | alert-destructive', function (hooks) {
  setupRenderingTest(hooks)

  test('a destructive alert, in the destructive colour', async function () {
    await render(<template><AlertDestructive /></template>)
    const alert = new DestructiveAlert()
    await alert.read('variant').should.equal('destructive')
    await alert.read('title').should.equal('Payment failed')
    await alert.read('hasIcon').should.be.true()
    // its text is --destructive
    await alert.styleOf('element', 'color').should.equal(await alert.read('destructiveColor'))
    // and so is its description: upstream's 90% of --destructive is 4.49:1 on --card, under
    // AA's 4.5:1 for small text, so Joinery gives it the full colour
    await alert
      .styleOf(alert.part('description'), 'color')
      .should.equal(await alert.read('destructiveColor'))

    await a11yAudit()
  })
})
