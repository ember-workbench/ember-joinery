import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { PortalFixture } from 'test-app/tests/helpers/harnesses/primitives/portal'
import {
  PORTALS,
  Portal,
  PortalTarget,
  PortalTargets,
  findNearestTarget,
  wormhole,
} from '@ember-joinery/primitives/portal'

class State {
  @tracked shown = true
  @tracked count = 0
  increment = () => (this.count += 1)
}

const fixture = (id: string) => new PortalFixture(id)

module('Integration | primitives | portal', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders into the nearest target by name', async function () {
    await render(
      <template>
        <PortalTargets />
        <div data-test-origin>
          <Portal @to="popover"><p data-test-moved>Moved</p></Portal>
        </div>
      </template>,
    )
    // in the popover target
    await fixture('moved').read('isInTarget', PORTALS.popover).should.be.true()
    // not where the portal is
    await fixture('moved').read('isInFixture', 'origin').should.be.false()
    await a11yAudit()
  })

  test('it takes the full target names too, and a target of your own', async function () {
    await render(
      <template>
        <PortalTargets />
        <PortalTarget @name="sidebar" data-test-sidebar />
        <Portal @to={{PORTALS.tooltip}}><p data-test-tip>Tip</p></Portal>
        <Portal @to="sidebar"><p data-test-side>Side</p></Portal>
      </template>,
    )
    await fixture('tip').read('isInTarget', PORTALS.tooltip).should.be.true()
    // in the registered target
    await fixture('side').read('isInFixture', 'sidebar').should.be.true()
    await a11yAudit()
  })

  test('a target of your own can come after the portal, or later still', async function () {
    const state = new State()
    state.shown = false
    await render(
      <template>
        <Portal @to="tray"><p data-test-note>Note</p></Portal>
        <PortalTarget @name="tray" data-test-first-tray />
        {{#if state.shown}}
          <section><PortalTarget @name="tray" data-test-second-tray /></section>
        {{/if}}
      </template>,
    )
    // found once the render was over
    await fixture('note').read('isInFixture', 'first-tray').should.be.true()

    state.shown = true
    await settled()
    // the nearest registered target still holds it
    await fixture('note').read('isInFixture', 'first-tray').should.be.true()
    await a11yAudit()
  })

  test('the content stays the component’s own: its state and its actions', async function () {
    const state = new State()
    await render(
      <template>
        <PortalTargets />
        {{#if state.shown}}
          <Portal @to="modal">
            <button
              data-test-count
              type="button"
              {{on "click" state.increment}}
            >{{state.count}}</button>
          </Portal>
        {{/if}}
      </template>,
    )
    await fixture('count').locate().click()
    // its actions run and it re-renders in place
    await fixture('count').textOf().should.equal('1')
    await fixture('count').read('isInTarget', PORTALS.modal).should.be.true()

    state.shown = false
    await settled()
    // it goes with its component
    await fixture('count').locate().should.be.absent()
    await a11yAudit()
  })

  test('@append adds to the target; without it the content replaces it', async function () {
    const host = document.createElement('div')
    host.setAttribute('data-test-host', '')
    host.innerHTML = '<p data-test-existing>Existing</p>'
    document.getElementById('ember-testing')!.append(host)
    await render(
      <template>
        <Portal @to={{host}} @append={{true}}><p data-test-added>Added</p></Portal>
      </template>,
    )
    // kept
    await fixture('existing').read('isInFixture', 'host').should.be.true()
    // added after it
    await fixture('added').read('isInFixture', 'host').should.be.true()

    await render(
      <template>
        <Portal @to={{host}}><p data-test-replaced>Replaced</p></Portal>
      </template>,
    )
    // replaced
    await fixture('existing').read('isInFixture', 'host').should.be.false()
    await fixture('replaced').read('isInFixture', 'host').should.be.true()
    host.remove()
    await a11yAudit()
  })

  test('@wormhole takes an id or a selector, as ember-wormhole does', async function () {
    await render(
      <template>
        <Portal @wormhole="later"><p data-test-arrived>Arrived</p></Portal>
        <div id="later" data-test-later></div>
      </template>,
    )
    // found once the render was over
    await fixture('arrived').read('isInFixture', 'later').should.be.true()
    await the(wormhole('#later')).should.equal(fixture('later').element)
    await a11yAudit()
  })

  test('without a target, it renders at the end of <body>, as Radix’s does', async function () {
    await render(
      <template>
        <Portal><p data-test-at-body>At the end of body</p></Portal>
      </template>,
    )
    await the(fixture('at-body').element.parentElement).should.equal(document.body)
    await a11yAudit()
  })

  test('findNearestTarget looks up from the origin', async function () {
    await render(
      <template>
        <section id="outer">
          <div data-portal-name={{PORTALS.popover}} id="outer-target"></div>
          <section id="inner">
            <div data-portal-name={{PORTALS.popover}} id="inner-target"></div>
            <span data-test-origin></span>
          </section>
        </section>
      </template>,
    )
    const origin = fixture('origin').element
    // the nearest
    await the(findNearestTarget(origin, 'popover')?.id).should.equal('inner-target')
    // a selector
    await the(findNearestTarget(origin, '#outer-target')?.id).should.equal('outer-target')
    await a11yAudit()
  })
})
