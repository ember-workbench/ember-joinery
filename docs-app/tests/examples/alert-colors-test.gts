import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AlertHarness } from '@ember-joinery/test-support'
import AlertColors from 'docs-app/examples/alert-colors'

/** The alert, with the styles that the amber classes give. */
class Alert extends AlertHarness {
  /** A computed style of a probe with the amber classes, put in the alert for the read. */
  amberStyle(property: string): string {
    const probe = document.createElement('span')
    probe.className = 'bg-amber-50 text-amber-900 border-amber-200'
    this.element.append(probe)
    const value = getComputedStyle(probe).getPropertyValue(property)
    probe.remove()
    return value
  }
}

module('Example | alert-colors', function (hooks) {
  setupRenderingTest(hooks)

  test('utility classes give it amber colours, over its own', async function () {
    await render(<template><AlertColors /></template>)
    const alert = new Alert()
    await alert.read('title').should.equal('Your subscription will expire in 3 days.')
    await alert.read('variant').should.equal('default')
    const background = await alert.read('amberStyle', 'background-color')
    const color = await alert.read('amberStyle', 'color')
    const border = await alert.read('amberStyle', 'border-top-color')
    // bg-amber-50 wins
    await alert.styleOf('element', 'background-color').should.equal(background)
    // text-amber-900 wins
    await alert.styleOf('element', 'color').should.equal(color)
    // border-amber-200 wins
    await alert.styleOf('element', 'border-top-color').should.equal(border)
    await a11yAudit()
  })
})
