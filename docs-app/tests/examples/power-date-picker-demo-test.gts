import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import PowerDatePickerDemo from 'docs-app/examples/power-date-picker-demo'

module('Example | power-date-picker-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a check-in day and a stay, each chosen in its calendar', async function () {
    await render(<template><PowerDatePickerDemo /></template>)
    const checkIn = new DatePickerHarness('check-in')
    const stay = new DatePickerHarness('stay')

    // its label, then its value
    await checkIn.read('label').should.equal('Check-in November 12, 2026')
    await stay.read('text').should.equal('Nov 12 – 16, 2026')
    await stay.read('isRange').should.be.true()

    await checkIn.open()
    // it opens on the day chosen
    await checkIn.calendar.read('focusedDay').should.equal('2026-11-12')
    await checkIn.calendar.select('2026-11-14')
    await checkIn.read('text').should.equal('November 14, 2026')
    await checkIn.read('isOpen').should.be.false()

    await stay.open()
    await stay.calendar.select('2026-11-20')
    // one night chosen: the stay is as it was
    await stay.read('text').should.equal('Nov 12 – 16, 2026')
    await stay.calendar.select('2026-11-23')
    await stay.read('text').should.equal('Nov 20 – 23, 2026')
    await stay.read('isOpen').should.be.false()
    await a11yAudit()
  })
})
