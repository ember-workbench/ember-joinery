import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  AppShell,
  RailAction,
  RailButton,
  ShellModalItems,
  ShellToolbarItems,
} from '@ember-joinery/ember'
import {
  POSTURE_INPUTS as P,
  RailButtonHarness,
  ShellSurfaceHarness,
  ShellToolbarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'

/** An app whose capture route owns a modal: when the route goes, the modal goes with it. */
class State {
  @tracked route = true
  @tracked open = true
  /** The properties that animated in the rail when the route changed. */
  movedAtLeave: string[] | undefined

  setOpen = (open: boolean): void => {
    this.open = open
  }

  /** Close, then change the route. */
  leave = async (close: () => Promise<void>): Promise<void> => {
    await close()
    this.movedAtLeave = new ShellToolbarHarness().animatedProperties
    this.route = false
  }
}

const rendered = async (state: State) => {
  await render(
    <template>
      <AppShell @name="app" as |shell|>
        <shell.Toolbar><RailButton @label="Menu" /></shell.Toolbar>
        <shell.Main>
          <ShellToolbarItems>
            <RailButton @label="Search" />
            <RailAction @label="Camera" />
          </ShellToolbarItems>
        </shell.Main>
        {{#if state.route}}
          <shell.Modal
            @name="capture"
            @label="Capture"
            @open={{state.open}}
            @onOpenChange={{state.setOpen}}
            as |modal|
          >
            <ShellModalItems>
              <RailButton @name="back" @label="Back" {{on "click" (fn state.leave modal.close)}} />
              <RailButton @label="Flash" />
            </ShellModalItems>
            <p>The camera</p>
          </shell.Modal>
        {{/if}}
      </AppShell>
    </template>,
  )
  await new ShellSurfaceHarness('capture').grown()
  return new ShellToolbarHarness()
}

module('Integration | components | shell | a route that owns a modal is left', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('close, then change the route: the two sets have their controls during the change', async function () {
    const state = new State()
    const rail = await rendered(state)
    await rail.moved()
    await the(rail.railSet).should.equal('modal')

    // The press, with no wait for the motion.
    new RailButtonHarness('back').element.click()
    await rerender()
    // the set of the page comes
    await the(rail.railSet).should.equal('main')
    await the(rail.setControlNames('main')).should.eql(['Menu', 'Search', 'Camera'])
    // the set of the modal still has its controls: they fade
    await the(rail.setControlNames('modal')).should.eql(['Back', 'Flash'])
    await the(rail.animatedProperties.includes('opacity')).should.be.true()
    // the route waits
    await the(state.route).should.be.true()

    await settled()
    // the route changed when no control of the rail moved
    await the(state.movedAtLeave).should.eql([])
    await the(state.route).should.be.false()
    await the(rail.setControlNames('modal')).should.eql([])
    await the(new ShellSurfaceHarness('capture').exists).should.be.false()
  })

  test('the close of a surface resolves, also when the surface is closed', async function () {
    const state = new State()
    let close: (() => Promise<void>) | undefined
    const keep = (api: { close: () => Promise<void> }): void => {
      close = api.close
    }
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main />
          <shell.Sheet
            @label="New post"
            @forceMount={{true}}
            @open={{state.open}}
            @onOpenChange={{state.setOpen}}
            as |sheet|
          >{{keep sheet}}</shell.Sheet>
        </AppShell>
      </template>,
    )
    await close!()
    await the(state.open).should.be.false()
    await close!()
    await the(state.open).should.be.false()
  })
})
