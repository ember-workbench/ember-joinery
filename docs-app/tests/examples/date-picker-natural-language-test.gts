import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  DatePickerHarness,
  FieldHarness,
  InputGroupHarness,
  the,
} from '@ember-joinery/test-support'
import DatePickerNaturalLanguage from 'docs-app/examples/date-picker-natural-language'

const written = (date: Date) =>
  date.toLocaleDateString('en-US', { day: '2-digit', month: 'long', year: 'numeric' })

function inDays(days: number): Date {
  const today = new Date()
  return new Date(today.getFullYear(), today.getMonth(), today.getDate() + days)
}

module('Example | date-picker-natural-language', function (hooks) {
  setupRenderingTest(hooks)

  test('words become a date: "In 2 days", "tomorrow", and a pick writes the date out', async function () {
    await render(<template><DatePickerNaturalLanguage /></template>)
    const field = new FieldHarness()
    const input = new InputGroupHarness()
    const picker = new DatePickerHarness()
    await field.read('label').should.equal('Schedule Date')
    await input.read('value').should.equal('In 2 days')
    await input.read('placeholder').should.equal('Tomorrow or next week')
    await the(field.text.includes(`published on ${written(inDays(2))}.`)).should.be.true()
    await a11yAudit()

    await input.fillIn('tomorrow')
    // field.text
    await the(field.text.includes(`published on ${written(inDays(1))}.`)).should.be.true()
    await input.fillIn('not a date')
    // words it can’t read change nothing
    await the(field.text.includes(`published on ${written(inDays(1))}.`)).should.be.true()

    await picker.open()
    await picker.calendar.read('isSelected', inDays(1)).should.be.true()
    // month and year dropdowns
    await the(Boolean(picker.calendar.yearDropdown())).should.be.true()
    // The year dropdown ends with this year, so near its end the test picks an earlier day.
    const later = inDays(10)
    const day = later.getFullYear() === new Date().getFullYear() ? later : inDays(-10)
    await picker.pick(day)
    await picker.read('isOpen').should.be.false()
    await input.read('value').should.equal(written(day))
    await the(field.text.includes(`published on ${written(day)}.`)).should.be.true()
    await a11yAudit()
  })
})
