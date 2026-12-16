import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  POSTURE_INPUTS,
  RailTabsHarness,
  ShellListHarness,
  ShellSplitHarness,
  setupDevicePosture,
} from '@ember-joinery/test-support'
import AppShellList from 'docs-app/examples/app-shell-list'

module('Example | app-shell-list', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the cafes are in groups, and a long name is cut', async function () {
    await render(<template><AppShellList /></template>)
    const list = new ShellListHarness('cafes')
    await list.read('titles').should.eql(['To fix', 'Toronto', 'Lisbon'])
    await list.read('cutRows').should.have.length(1)
    await new ShellSplitHarness('cafes').read('isSplit').should.be.false()
    await a11yAudit()
  })

  test('the Post step is locked until the user chooses a cafe', async function () {
    await render(<template><AppShellList /></template>)
    const steps = new RailTabsHarness('steps')
    const list = new ShellListHarness('cafes')
    await steps.read('locked').should.eql(['Post'])
    await steps.select('Post')
    await steps.read('selected').should.equal('Cafe')
    await list.press('Sol')
    await steps.read('locked').should.eql([])
    await steps.select('Post')
    await steps.read('selected').should.equal('Post')
    await a11yAudit()
  })

  test('open in landscape, the list and the detail are side by side', async function () {
    await render(<template><AppShellList /></template>)
    posture.set(POSTURE_INPUTS.openLandscape)
    await settled()
    const split = new ShellSplitHarness('cafes')
    await split.read('isSplit').should.be.true()
    await new ShellListHarness('cafes').press('Sol')
    await split.textOf('detail').should.include('Sol')
    await a11yAudit()
  })
})
