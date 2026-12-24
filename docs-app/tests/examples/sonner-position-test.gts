import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ButtonHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import SonnerPosition from 'docs-app/examples/sonner-position'

const POSITIONS = [
  'top-left',
  'top-center',
  'top-right',
  'bottom-left',
  'bottom-center',
  'bottom-right',
]

module('Example | sonner-position', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('each button shows the toast in its corner, in a list of its own', async function () {
    await render(
      <template>
        <SonnerPosition />
        <Toaster />
      </template>,
    )
    const buttons = ButtonHarness.findAll()
    await the(buttons.map(button => button.label)).should.eql([
      'Top Left',
      'Top Center',
      'Top Right',
      'Bottom Left',
      'Bottom Center',
      'Bottom Right',
    ])
    for (const button of buttons) await button.click()

    const toaster = new ToasterHarness()
    // one list for each position
    await the([...toaster.positions].sort()).should.eql([...POSITIONS].sort())
    for (const position of POSITIONS) {
      const toast = toaster.toasts.find(each => each.position === position)
      // `a toast at ${position}`
      await the(toast?.title).should.equal('Event has been created')
    }
    const topLeft = toaster.lists.find(list => list.dataset['testJnValue'] === 'top-left')!
    const box = await toaster.boxOf(topLeft)
    // 24px from the left
    await the(box.left).should.equal(24)
    // and the top
    await the(box.top).should.equal(24)
    await a11yAudit()
  })
})
