import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import PowerDateRangePickerInput from 'docs-app/examples/power-date-range-picker-input'

module('Example | power-date-range-picker-input', function (hooks) {
  setupRenderingTest(hooks)

  test('both dates typed, or chosen in the calendar', async function () {
    await render(<template><PowerDateRangePickerInput /></template>)
    const trip = new DatePickerHarness('trip')

    await trip.read('label').should.equal('Trip')
    await trip.read('isEmpty').should.be.true()
    await trip.read('triggerLabel').should.equal('Select dates')

    await trip.typeDate('Mar 4, 2026 - Mar 9, 2026')
    await trip.read('text').should.equal('Mar 4, 2026 – Mar 9, 2026')

    await trip.open()
    await trip.calendar.read('selected').should.have.length(6)
    await trip.calendar.selectRange('2026-03-16', '2026-03-20')
    await trip.read('text').should.equal('Mar 16, 2026 – Mar 20, 2026')
    await trip.isFocusedAt('input').should.be.true()
    await a11yAudit()
  })
})
