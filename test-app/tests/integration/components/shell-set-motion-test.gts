import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import type { TOC } from '@ember/component/template-only'
import {
  AppShell,
  RailAction,
  RailButton,
  RailTabs,
  ShellToolbarItems,
  type AppShellMotion,
} from '@ember-joinery/ember'
import {
  AppShellHarness,
  POSTURE_INPUTS as P,
  ShellToolbarHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'

class State {
  @tracked modal = false
  @tracked motion: AppShellMotion = 'auto'

  setModal = (open: boolean): void => {
    this.modal = open
  }
}

/** A page set and a modal set, each with a button, a group of tabs and a main action. */
const Studio: TOC<{ Args: { state: State } }> = <template>
  <AppShell @name="app" @motion={{@state.motion}} as |shell|>
    <shell.Main>
      <ShellToolbarItems>
        <RailButton @label="Search" />
        <RailTabs @label="Sections" @value="posts" as |tabs|>
          <tabs.Tab @value="posts" @label="Posts" />
          <tabs.Tab @value="cafes" @label="Cafes" />
        </RailTabs>
        <RailAction @label="Camera" />
      </ShellToolbarItems>
    </shell.Main>
    <shell.Modal
      @label="Capture"
      @forceMount={{true}}
      @open={{@state.modal}}
      @onOpenChange={{@state.setModal}}
    >
      <:rail>
        <RailButton @label="Close" />
        <RailAction @label="Shutter" @push={{false}} />
        <RailTabs @label="Steps" @value="shoot" as |tabs|>
          <tabs.Tab @value="shoot" @label="Shoot" />
          <tabs.Tab @value="tell" @label="Tell" />
        </RailTabs>
      </:rail>
      <:default><p>The camera</p></:default>
    </shell.Modal>
  </AppShell>
</template>

const style = (element: Element) => getComputedStyle(element)
/** The scale of the transform of an element: 1 at its full size. */
const scaleOf = (element: Element) => new DOMMatrix(style(element).transform).a
const percent = (scale: number) => Math.round(scale * 100)
/** A time of the style sheet in seconds: a build can write `0.06s` as `60ms`. */
const time = (value: string) => parseFloat(value) / (value.trim().endsWith('ms') ? 1000 : 1)
const seconds = (value: string) => value.split(',').map(part => parseFloat(part))

const withReducedMotion = async (work: () => Promise<void>) => {
  const original = window.matchMedia
  window.matchMedia = ((query: string) =>
    /prefers-reduced-motion/.test(query)
      ? {
          ...original.call(window, query),
          matches: true,
          addEventListener() {},
          removeEventListener() {},
        }
      : original.call(window, query)) as typeof window.matchMedia
  try {
    await work()
  } finally {
    window.matchMedia = original
  }
}

module('Integration | components | shell | the motion of a rail set', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('the numbers of the motion are custom properties', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const root = style(new AppShellHarness('app').element)
    await the(time(root.getPropertyValue('--jn-rail-set-out'))).should.equal(0.18)
    await the(time(root.getPropertyValue('--jn-rail-set-in'))).should.equal(0.26)
    await the(time(root.getPropertyValue('--jn-rail-set-wait'))).should.equal(0.06)
    await the(parseFloat(root.getPropertyValue('--jn-rail-set-scale'))).should.equal(0.86)
    await the(time(root.getPropertyValue('--jn-rail-set-reduced'))).should.equal(0.12)
  })

  test('a set that does not show: a button and the tabs are at 0.86, the main action has its full size', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const [close, shutter, steps] = rail.setControls('modal')
    for (const control of [close!, shutter!, steps!]) {
      await the(style(control).opacity).should.equal('0')
      // it goes in 180 ms, with a transform and an opacity only
      await the(style(control).transitionProperty).should.equal('transform, opacity')
      await the(seconds(style(control).transitionDuration)).should.eql([0.18, 0.18])
    }
    await the(percent(scaleOf(close!))).should.equal(86)
    await the(percent(scaleOf(steps!))).should.equal(86)
    // the main action only fades
    await the(scaleOf(shutter!)).should.equal(1)
    // the tabs grow from their own centre
    const [x, y] = style(steps!).transformOrigin.split(' ').map(parseFloat)
    await the(Math.round(x! * 2)).should.equal(steps!.offsetWidth)
    await the(Math.round(y! * 2)).should.equal(steps!.offsetHeight)
  })

  test('a set that shows comes in 260 ms, 60 ms after the tap', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    const controls = rail.setControls('main')
    // the button, the tabs and the main action
    await the(controls).should.have.length(3)
    for (const control of controls) {
      await the(style(control).transitionProperty).should.equal('transform, opacity')
      await the(seconds(style(control).transitionDuration)).should.eql([0.26, 0.26])
      await the(seconds(style(control).transitionDelay)).should.eql([0.06, 0.06])
      await the(scaleOf(control)).should.equal(1)
    }
  })

  test('during a change, only transform and opacity animate, and the main action does not change its size', async function () {
    const state = new State()
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    state.modal = true
    await rerender()
    await the(rail.railSet).should.equal('modal')
    const [close, shutter] = rail.setControls('modal')
    // the first frame: the button starts small, the main action starts at its full size
    await the(scaleOf(close!) < 0.9).should.be.true()
    await the(scaleOf(shutter!)).should.equal(1)
    await the(Number(style(shutter!).opacity) < 1).should.be.true()
    // The set itself changes its visibility in one step: that is no work for a frame.
    const moves = rail.animatedProperties.filter(name => name !== 'visibility')
    await the(moves).should.eql(['opacity', 'transform'])
    await settled()
    await rail.moved()
    await the(scaleOf(close!)).should.equal(1)
    await the(style(shutter!).opacity).should.equal('1')
  })

  test('with reduced motion, a set is a plain fade of 120 ms', async function () {
    await withReducedMotion(async () => {
      const state = new State()
      await render(<template><Studio @state={{state}} /></template>)
      const rail = new ShellToolbarHarness()
      await the(new AppShellHarness('app').motion).should.equal('reduced')
      const controls = [...rail.setControls('main'), ...rail.setControls('modal')]
      // a button, a group of tabs and a main action in each set
      await the(controls).should.have.length(6)
      for (const control of controls) {
        await the(style(control).transitionProperty).should.equal('opacity')
        await the(seconds(style(control).transitionDuration)).should.eql([0.12])
        await the(scaleOf(control)).should.equal(1)
      }
    })
  })

  test('with @motion="none", a set changes with no motion', async function () {
    const state = new State()
    state.motion = 'none'
    await render(<template><Studio @state={{state}} /></template>)
    const rail = new ShellToolbarHarness()
    await the(new AppShellHarness('app').motion).should.equal('none')
    state.modal = true
    await rerender()
    await the(rail.animatedProperties).should.eql([])
    const [close] = rail.setControls('modal')
    await the(style(close!).opacity).should.equal('1')
    await the(scaleOf(close!)).should.equal(1)
    await settled()
  })

  test('@motion="reduced" gives the plain fade, also when the user did not ask for it', async function () {
    const state = new State()
    state.motion = 'reduced'
    await render(<template><Studio @state={{state}} /></template>)
    await the(new AppShellHarness('app').motion).should.equal('reduced')
  })
})
