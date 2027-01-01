import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, CardHarness } from '@ember-joinery/test-support'
import CalendarRange from 'docs-app/examples/calendar-range'

// The example disables the days after today, so what can be pressed depends on the date. Here,
// `new Date()` is always 15 March. `Date.now()` stays real: Ember's timers read it.
const TODAY = new Date(2026, 2, 15, 12)
const RealDate = Date

module('Example | calendar-range', function (hooks) {
  setupRenderingTest(hooks)

  hooks.beforeEach(function () {
    globalThis.Date = new Proxy(RealDate, {
      construct: (target, args, newTarget) =>
        Reflect.construct(target, args.length ? args : [TODAY], newTarget) as Date,
    })
  })

  hooks.afterEach(function () {
    globalThis.Date = RealDate
  })

  test('two months in a card, with a month-long range from 12 January, and the future disabled', async function () {
    await render(<template><CalendarRange /></template>)
    const calendar = new CalendarHarness()
    const year = TODAY.getFullYear()
    await new CardHarness().read('exists').should.be.true()
    await calendar.read('captions').should.eql([`January ${year}`, `February ${year}`])
    await calendar.read('rangePosition', new Date(year, 0, 12)).should.equal('start')
    await calendar.read('rangePosition', new Date(year, 0, 20)).should.equal('middle')
    await calendar.read('rangePosition', new Date(year, 1, 11)).should.equal('end')
    await calendar.read('selectedDays').should.have.length(31)

    await calendar.select(new Date(year, 0, 5))
    // an earlier press moves the start
    await calendar.read('rangePosition', new Date(year, 0, 5)).should.equal('start')

    await calendar.next()
    await calendar.next()
    await calendar.read('captions').should.eql([`March ${year}`, `April ${year}`])
    await calendar.read('isDisabled', new Date(year, 2, 15)).should.be.false()
    // days after today are disabled
    await calendar.read('isDisabled', new Date(year, 2, 16)).should.be.true()
    await a11yAudit()
  })
})
