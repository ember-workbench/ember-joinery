import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness, FieldHarness, InputHarness, the } from '@ember-joinery/test-support'
import DatePickerTime from 'docs-app/examples/date-picker-time'

const monthName = (date: Date) => new Intl.DateTimeFormat('en-US', { month: 'long' }).format(date)

module('Example | date-picker-time', function (hooks) {
  setupRenderingTest(hooks)

  test('a date picker beside a time input, in one row', async function () {
    await render(<template><DatePickerTime /></template>)
    const [date, time] = FieldHarness.findAll()
    const picker = new DatePickerHarness()
    const input = new InputHarness()
    await the(date?.label).should.equal('Date')
    await the(time?.label).should.equal('Time')
    await picker.read('text').should.equal('Select date')
    await input.read('type').should.equal('time')
    await input.read('value').should.equal('10:30:00')
    await a11yAudit()

    await picker.open()
    // month and year dropdowns
    await the(Boolean(picker.calendar.yearDropdown())).should.be.true()
    const today = new Date()
    const day = new Date(today.getFullYear(), today.getMonth(), 21)
    await picker.pick(day)
    // a pick closes it
    await picker.read('isOpen').should.be.false()
    await picker.read('text').should.equal(`${monthName(day)} 21st, ${day.getFullYear()}`)

    await input.fillIn('08:15:30')
    await input.read('value').should.equal('08:15:30')
    await a11yAudit()
  })
})
