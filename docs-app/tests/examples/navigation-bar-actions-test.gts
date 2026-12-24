import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, NavigationBarHarness } from '@ember-joinery/test-support'
import NavigationBarActions from 'docs-app/examples/navigation-bar-actions'

/** The new contact's bar: a page object, with the labels of its buttons. */
class NewContactBar extends NavigationBarHarness {
  /** The label of each button in the bar, in order. */
  get buttonLabels(): string[] {
    return this.findAll(ButtonHarness).map(button => button.label)
  }
}

module('Example | navigation-bar-actions', function (hooks) {
  setupRenderingTest(hooks)

  test('actions on each side of the title, and a hard edge', async function () {
    await render(<template><NavigationBarActions /></template>)
    const bar = new NewContactBar()

    await bar.read('title').should.equal('New contact')
    await bar.attributeOf('element', 'data-scroll-edge').should.equal('hard')
    await bar.read('buttonLabels').should.eql(['Cancel', 'More', 'Done'])
    await bar.textOf('leading').should.equal('Cancel')
    await bar.textOf('trailing').should.equal('Done')
    await a11yAudit()
  })
})
