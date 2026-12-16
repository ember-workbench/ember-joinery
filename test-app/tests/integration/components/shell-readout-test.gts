import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { clearRender, render, waitUntil } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShell, RailButton, ShellReadout, ShellToolbarItems } from '@ember-joinery/ember'
import {
  POSTURE_INPUTS as P,
  ShellReadoutHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'

const wait = (time: number) => new Promise(resolve => setTimeout(resolve, time))

module('Integration | components | shell | the readout', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, P.closedPortrait)

  const rendered = async () => {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main>
            <ShellToolbarItems>
              <RailButton @label="Search" />
              <RailButton @label="Share" />
            </ShellToolbarItems>
            <ShellReadout @name="rail" />
          </shell.Main>
        </AppShell>
      </template>,
    )
    return new ShellReadoutHarness('rail')
  }

  test('one line says the posture, the surface, the widths and each rail set', async function () {
    const readout = await rendered()
    // The first line is from before the shell has its posture: the next one has it.
    await waitUntil(() => readout.line.includes('main*'), { timeout: 2000 })
    // The set that shows has `*`, its number of controls, the place of the first, `v` and 1.
    await the(readout.line).should.match(
      /^rail closedPortrait page in\d+ out\d+ \| main\*:2@-?\d+,-?\d+\/v1( |$)/,
    )
    await a11yAudit()
  })

  test('it reads the shell again each 500 ms', async function () {
    const readout = await rendered()
    posture.set(P.openLandscape)
    await waitUntil(() => readout.line.startsWith('rail openLandscape '), { timeout: 2000 })
    await the(readout.line).should.include('rail openLandscape page')
  })

  test('it stops its timer when it is destroyed', async function () {
    const { element } = await rendered()
    await clearRender()
    element.textContent = ''
    await wait(700)
    await the(element.textContent).should.equal('')
  })
})
