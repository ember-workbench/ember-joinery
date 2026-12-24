import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  DatePickerHarness,
  FieldHarness,
  InputGroupHarness,
  pressKey,
  the,
} from '@ember-joinery/test-support'
import DatePickerInput from 'docs-app/examples/date-picker-input'

const written = (date: Date) =>
  date.toLocaleDateString('en-US', { day: '2-digit', month: 'long', year: 'numeric' })

module('Example | date-picker-input', function (hooks) {
  setupRenderingTest(hooks)

  test('type a date or pick one: ArrowDown or the calendar button opens it, and a pick writes the input', async function () {
    await render(<template><DatePickerInput /></template>)
    // Upstream's date, `new Date("2025-06-01")`: midnight UTC, so the 1st or the 31st of May.
    const start = new Date('2025-06-01')
    const field = new FieldHarness()
    const input = new InputGroupHarness()
    const picker = new DatePickerHarness()
    await field.read('label').should.equal('Subscription Date')
    await input.read('value').should.equal(written(start))
    await input.read('placeholder').should.equal('June 01, 2025')
    await the(picker.trigger.getAttribute('aria-label')).should.equal('Select date')
    await a11yAudit()

    await input.focus()
    await pressKey('ArrowDown')
    // ArrowDown in the input opens it
    await picker.read('isOpen').should.be.true()
    await picker.calendar.read('isSelected', start).should.be.true()
    await picker.read('align').should.equal('end')
    await a11yAudit()

    await picker.pick('2025-06-15')
    // a pick closes it
    await picker.read('isOpen').should.be.false()
    await input.read('value').should.equal('June 15, 2025')

    await input.fillIn('July 04, 2025')
    await picker.open()
    // the calendar follows what you type
    await picker.calendar.read('months').should.eql(['2025-07-01'])
    await picker.calendar.read('isSelected', '2025-07-04').should.be.true()
    await a11yAudit()
  })
})
