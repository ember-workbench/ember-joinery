import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, triggerKeyEvent } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShell, RailTabs, ShellToolbarItems } from '@ember-joinery/ember'
import {
  POSTURE_INPUTS as P,
  RailTabsHarness,
  ShellToolbarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'

class State {
  @tracked step = 'shoot'
  @tracked postLocked = true
  refused: string[] = []

  setStep = (step: string): void => {
    this.step = step
  }
  refuse = (step: string): void => {
    this.refused.push(step)
  }
}

const rendered = async (state: State) => {
  await render(
    <template>
      <AppShell @name="app" as |shell|>
        <shell.Main>
          <ShellToolbarItems>
            <RailTabs
              @name="steps"
              @label="Steps"
              @value={{state.step}}
              @onValueChange={{state.setStep}}
              @onLocked={{state.refuse}}
              as |tabs|
            >
              <tabs.Tab @value="shoot" @label="Shoot" />
              <tabs.Tab @value="tell" @label="Tell" />
              <tabs.Tab @value="post" @label="Post" @locked={{state.postLocked}} />
            </RailTabs>
          </ShellToolbarItems>
        </shell.Main>
      </AppShell>
    </template>,
  )
  return new RailTabsHarness('steps')
}

module('Integration | components | shell | a locked tab of the rail', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('a locked tab is dim and disabled for assistive technology', async function () {
    const tabs = await rendered(new State())
    await the(tabs.locked).should.eql(['Post'])
    const post = tabs.tabs[2]!
    await the(post.getAttribute('aria-disabled')).should.equal('true')
    await tabs.styleOf(post, 'opacity').should.equal('0.32')
    // a tab that is not locked has no mark
    await the(tabs.tabs[1]!.hasAttribute('aria-disabled')).should.be.false()
    await a11yAudit()
  })

  test('a press on a locked tab does not change the value, and the app hears which tab', async function () {
    const state = new State()
    const tabs = await rendered(state)
    await tabs.select('Post')
    await the(tabs.selected).should.equal('Shoot')
    await the(state.step).should.equal('shoot')
    await the(state.refused).should.eql(['post'])
    // a tab that is not locked still works
    await tabs.select('Tell')
    await the(tabs.selected).should.equal('Tell')
    await the(state.refused).should.eql(['post'])
  })

  test('a touch in the strip on a locked tab does not change the value', async function () {
    const state = new State()
    const tabs = await rendered(state)
    await new ShellToolbarHarness().tap(tabs.tabs[2]!)
    await the(tabs.selected).should.equal('Shoot')
    await the(state.refused).should.eql(['post'])
  })

  test('Enter on a locked tab does not change the value', async function () {
    const state = new State()
    const tabs = await rendered(state)
    await triggerKeyEvent(tabs.tabs[2]!, 'keydown', 'Enter')
    await the(tabs.selected).should.equal('Shoot')
    await the(state.step).should.equal('shoot')
  })

  test('a tab that is no more locked works again', async function () {
    const state = new State()
    const tabs = await rendered(state)
    state.postLocked = false
    await tabs.select('Post')
    await the(tabs.locked).should.eql([])
    await the(tabs.selected).should.equal('Post')
    await the(state.refused).should.eql([])
  })
})
