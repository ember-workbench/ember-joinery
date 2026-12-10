import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import ControllableStateDisclosure from 'docs-app/examples/controllable-state-disclosure'
import { ExampleHarness } from 'docs-app/tests/helpers/harnesses/examples/controllable-state-disclosure'

module('Example | controllable-state-disclosure', function (hooks) {
  setupRenderingTest(hooks)

  test('one disclosure keeps its own state, the other its parent’s', async function () {
    await render(<template><ControllableStateDisclosure /></template>)
    const example = new ExampleHarness()

    // @defaultOpen starts it open
    await example.uncontrolled.read('isOpen').should.be.true()
    await example.uncontrolled.toggle()
    // it changes itself
    await example.uncontrolled.read('isOpen').should.be.false()

    await example.controlled.read('isOpen').should.be.false()
    await example.controlled.toggle()
    // the parent took the change
    await example.controlled.read('isOpen').should.be.true()
    await example.read('parentState').should.equal('open')

    await example.closeFromOutside()
    // and the parent can close it
    await example.controlled.read('isOpen').should.be.false()
    await example.read('parentState').should.equal('closed')
    await a11yAudit()
  })
})
