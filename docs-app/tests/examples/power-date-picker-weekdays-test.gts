import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import PowerDatePickerWeekdays from 'docs-app/examples/power-date-picker-weekdays'

module('Example | power-date-picker-weekdays', function (hooks) {
  setupRenderingTest(hooks)

  test('a weekday in November or December, written in full', async function () {
    await render(<template><PowerDatePickerWeekdays /></template>)
    const shipsOn = new DatePickerHarness('ships-on')

    await shipsOn.read('text').should.equal('Wednesday, November 18, 2026')
    await shipsOn.attributeOf('trigger', 'aria-describedby').should.equal('ships-on-hint')
    await shipsOn.open()
    const calendar = shipsOn.calendar
    // a Saturday
    await calendar.read('isDayDisabled', '2026-11-21').should.be.true()
    // before November 2nd
    await calendar.read('isDayDisabled', '2026-11-01').should.be.true()
    await calendar.read('isPreviousDisabled').should.be.true()

    await calendar.focusDay('2026-11-20')
    await calendar.pressKey('ArrowRight')
    // the keyboard passes over the weekend
    await calendar.read('focusedDay').should.equal('2026-11-23')

    await shipsOn.select('2026-12-04')
    await shipsOn.read('text').should.equal('Friday, December 4, 2026')
    await a11yAudit()
  })
})
