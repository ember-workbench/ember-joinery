import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, CardHarness } from '@ember-joinery/test-support'
import CalendarRange from 'docs-app/examples/calendar-range'

module('Example | calendar-range', function (hooks) {
  setupRenderingTest(hooks)

  test('two months in a card, with a month-long range from 12 January, and the future disabled', async function () {
    await render(<template><CalendarRange /></template>)
    const calendar = new CalendarHarness()
    const year = new Date().getFullYear()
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
    const tomorrow = new Date(
      new Date().getFullYear(),
      new Date().getMonth(),
      new Date().getDate() + 1,
    )
    if (
      calendar.months.some(month => new Date(`${month}T00:00`).getMonth() === tomorrow.getMonth())
    ) {
      // days after today are disabled
      await calendar.read('isDisabled', tomorrow).should.be.true()
    }
    await a11yAudit()
  })
})
