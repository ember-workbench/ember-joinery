import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import PowerDateRangePickerDemo from 'docs-app/examples/power-date-range-picker-demo'

module('Example | power-date-range-picker-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('three weeks from January 20th, chosen again in two presses', async function () {
    await render(<template><PowerDateRangePickerDemo /></template>)
    const range = new DatePickerHarness('range')

    await range.read('text').should.equal('Jan 20 – Feb 9, 2026')
    await range.read('label').should.equal('Date Picker Range Jan 20 – Feb 9, 2026')
    await range.open()
    await range.calendar.read('month').should.equal('January 2026')
    // focus on its first day
    await range.calendar.read('focusedDay').should.equal('2026-01-20')

    await range.calendar.select('2026-01-05')
    await range.read('isOpen').should.be.true()
    await range.calendar.select('2026-01-09')
    await range.read('isOpen').should.be.false()
    await range.read('text').should.equal('Jan 5 – 9, 2026')
    await a11yAudit()
  })
})
