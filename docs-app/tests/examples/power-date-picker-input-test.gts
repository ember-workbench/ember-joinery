import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import PowerDatePickerInput from 'docs-app/examples/power-date-picker-input'

module('Example | power-date-picker-input', function (hooks) {
  setupRenderingTest(hooks)

  test('type the date, or choose it from the calendar button', async function () {
    await render(<template><PowerDatePickerInput /></template>)
    const subscription = new DatePickerHarness('subscription')

    await subscription.read('label').should.equal('Subscription Date')
    await subscription.read('text').should.equal('June 01, 2025')
    await subscription.read('triggerLabel').should.equal('Select date')

    await subscription.typeDate('July 4, 2025')
    // read, then written back
    await subscription.read('text').should.equal('July 04, 2025')

    await subscription.pressKeyInInput('ArrowDown')
    // ArrowDown opens the calendar
    await subscription.read('isOpen').should.be.true()
    await subscription.calendar.read('month').should.equal('July 2025')
    await subscription.calendar.select('2025-07-15')
    await subscription.read('text').should.equal('July 15, 2025')
    await subscription.isFocusedAt('input').should.be.true()

    await subscription.open()
    await subscription.calendar.read('focusedDay').should.equal('2025-07-15')
    await a11yAudit()
  })
})
