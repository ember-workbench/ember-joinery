import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { settled } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import { isRailInset, systemRail } from '@ember-joinery/primitives/system-rail'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** Gives every rail probe the safe area at the right that Safari gives on the Duo. */
function emulateRail(): HTMLStyleElement {
  const style = document.createElement('style')
  style.textContent = '[data-jn-system-rail-probe] { padding-right: 84px !important; }'
  document.head.append(style)
  window.dispatchEvent(new Event('resize'))
  return style
}

module('Integration | primitives | system-rail', function (hooks) {
  setupRenderingTest(hooks)

  test('the Duo puts its rail in the safe area at the right only', async function () {
    // the Duo outer screen, portrait and landscape
    await the(isRailInset(0, 84)).should.be.true()
    // an iPhone in portrait, a desktop
    await the(isRailInset(0, 0)).should.be.false()
    // an iPhone in landscape
    await the(isRailInset(47, 47)).should.be.false()
    // an iPhone with the Dynamic Island in landscape
    await the(isRailInset(59, 59)).should.be.false()
    // a small inset
    await the(isRailInset(0, 12)).should.be.false()
    // an inset at the left: the rail column is at the right
    await the(isRailInset(84, 0)).should.be.false()
  })

  test('it reads the safe areas, and follows a change', async function () {
    const owner = {}
    const rail = systemRail(owner)
    // the test browser has no safe areas
    await the(rail.matches).should.be.false()
    const probe = new FixtureHarness('[data-jn-system-rail-probe]')
    // a hidden probe reads them
    await probe.read('count').should.equal(1)
    await probe.attributeOf('element', 'aria-hidden').should.equal('true')

    const style = emulateRail()
    // the safe area of the Duo: a rail
    await the(rail.matches).should.be.true()

    style.remove()
    window.dispatchEvent(new Event('resize'))
    // no safe area: no rail
    await the(rail.matches).should.be.false()

    destroy(owner)
    await settled()
    // the probe goes with its owner
    await probe.read('exists').should.be.false()
    const again = emulateRail()
    // and it stops listening
    await the(rail.matches).should.be.false()
    again.remove()
  })

  test('it has no rail where there is no window', async function () {
    await the(systemRail({}, undefined).matches).should.be.false()
  })
})
