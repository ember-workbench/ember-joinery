import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness, RootHarness } from 'test-app/tests/helpers/fixture'
import { render } from '@ember/test-helpers'

module('Integration | test helpers | FixtureHarness', function (hooks) {
  setupRenderingTest(hooks)

  test('it finds an element by data-test, data-case or id', async function () {
    await render(
      <template>
        <p data-test-note>Note</p>
        <p data-case="first">First</p>
        <p data-case="first">Again</p>
        <p id="plain">Plain</p>
      </template>,
    )
    await new FixtureHarness('note').textOf().should.equal('Note')
    await FixtureHarness.byCase('first', 1).textOf().should.equal('Again')
    await FixtureHarness.byCase('first').read('count').should.equal(2)
    await FixtureHarness.byId('plain').textOf().should.equal('Plain')
    await new RootHarness().textOf().should.include('Plain')
  })

  test('a missing element reads as absent, not as an error', async function () {
    await render(
      <template>
        <p data-test-note>Note</p>
      </template>,
    )
    await new FixtureHarness('gone').locate().should.be.absent()
    await new FixtureHarness('note').locate().should.not.be.absent()
    await new FixtureHarness('gone').read('exists').should.be.false()
  })
})
