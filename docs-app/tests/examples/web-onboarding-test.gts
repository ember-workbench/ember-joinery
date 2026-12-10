import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebOnboarding from 'docs-app/examples/web-onboarding'
import { phoneFrame, Onboarding } from 'docs-app/tests/helpers/harnesses/examples/web-onboarding'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-onboarding', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: four steps, one at a time, with a step indicator', async function () {
    await render(<template><WebOnboarding /></template>)
    const flow = new Onboarding()
    await flow.progress.read('value').should.equal(25)
    await flow.textOf('status').should.equal('Step 1 of 4')
    // the live region shows
    await flow.styleOf('status', 'position').should.equal('static')
    await flow.textOf('heading').should.equal('Name your workspace')
    // the first step has no Back
    await flow.button('back').read('exists').should.be.false()
    // the buttons are in the column
    await flow.styleOf('actions', 'position').should.equal('static')
    await flow.inputs[0]!.read('label').should.equal('Workspace name')
    await flow.inputs[0]!.fillIn('Fernbank Labs')

    await flow.button('continue').click()
    await flow.textOf('status').should.equal('Step 2 of 4')
    await flow.progress.read('value').should.equal(50)
    await flow.textOf('heading').should.equal('Invite your team')
    // focus goes to the heading
    await flow.isFocusedAt('heading').should.be.true()
    await flow.read('inputs').should.have.length(1)
    await flow.inputs[0]!.fillIn('grace@fernbank.test')
    await flow.button('add-invite').click()
    // the email field repeats
    await the(flow.inputs.map(input => input.label)).should.eql(['Teammate 1', 'Teammate 2'])
    await a11yAudit()

    await flow.button('continue').click()
    await flow.textOf('heading').should.equal('Pick a plan')
    await flow.plan.read('options').should.eql(['starter', 'team', 'business'])
    await flow.plan.read('value').should.equal('team')
    await flow.plan.choose('business')
    await a11yAudit()

    await flow.button('continue').click()
    await flow.textOf('status').should.equal('Step 4 of 4')
    await flow.progress.read('value').should.equal(100)
    await flow.textOf('heading').should.equal('You are all set')
    await flow.read('summary').should.include('Fernbank Labs')
    await flow.read('summary').should.include('1 invitation')
    await flow.read('summary').should.include('Business')

    await flow.button('back').click()
    await flow.textOf('status').should.equal('Step 3 of 4')
    // the step keeps its answer
    await flow.plan.read('value').should.equal('business')
    await a11yAudit()
  })

  test('Skip goes to the next step without an answer', async function () {
    await render(<template><WebOnboarding /></template>)
    const flow = new Onboarding()
    // the workspace needs a name
    await flow.button('skip').read('exists').should.be.false()
    await flow.button('continue').click()
    await flow.button('skip').click()
    await flow.textOf('heading').should.equal('Pick a plan')
    await flow.isFocusedAt('heading').should.be.true()
    await a11yAudit()
  })

  test('on a phone: the buttons are in a sticky bar at the bottom', async function () {
    const page = await phoneFrame('web-onboarding')
    const flow = new Onboarding({ within: page })
    await flow.styleOf('actions', 'position').should.equal('sticky')
    await flow.classesOf('actions').should.include('jn-material')
    const bar = await flow.boxOf('actions')
    // the full width
    await the(bar.width).should.equal(375)
    // at the bottom of the screen
    await the(Math.round(bar.bottom)).should.equal(800)
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => flow.isContinueTall)
    // a touch target
    await the((await flow.button('continue').boxOf()).height >= 44).should.be.true()
    await flow.button('continue').click()
    await flow.textOf('status').should.equal('Step 2 of 4')
    await flow.button('back').click()
    await flow.textOf('status').should.equal('Step 1 of 4')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: Back is on the right of Continue', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebOnboarding /></DirectionProvider>
      </template>,
    )
    const flow = new Onboarding()
    await flow.button('continue').click()
    await the(
      (await flow.button('back').boxOf()).left >= (await flow.button('continue').boxOf()).right,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: the header is a material, and the bar of buttons is one on a phone', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebOnboarding /></div>
      </template>,
    )
    const flow = new Onboarding()
    await flow.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    await flow.classesOf('actions').should.include('jn-material')
    // in a wide window the buttons are a plain row, which draws no glass
    await flow.styleOf('actions', 'display', '::before').should.equal('none')
    flow.removeGlass()
    // opaque
    await flow.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-onboarding | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the page has no controls or actions for the rail, and the rail does no harm', async function () {
    await render(<template><WebOnboarding /></template>)
    const app = new Onboarding()
    const main = new Region(() => app.main)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('items').should.eql([])
    // the form keeps its buttons
    await main.read('buttons').should.include('Continue')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await main.read('buttons').should.include('Continue')
  })
})
