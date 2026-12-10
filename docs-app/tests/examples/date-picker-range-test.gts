import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FieldHarness } from '@ember-joinery/test-support'
import DatePickerRange from 'docs-app/examples/date-picker-range'
import { DatePicker } from 'docs-app/tests/helpers/harnesses/examples/date-picker-range'

module('Example | date-picker-range', function (hooks) {
  setupRenderingTest(hooks)

  test('the button shows the range, 20 January for twenty nights, and two months pick another', async function () {
    await render(<template><DatePickerRange /></template>)
    const year = new Date().getFullYear()
    const field = new FieldHarness()
    const picker = new DatePicker()
    await field.read('label').should.equal('Date Picker Range')
    await picker.read('text').should.equal(`Jan 20, ${year} - Feb 09, ${year}`)
    // a calendar icon
    await picker.read('triggerIcons').should.have.length(1)
    await a11yAudit()

    await picker.open()
    await picker.calendar.read('captions').should.eql([`January ${year}`, `February ${year}`])
    await picker.calendar.read('rangePosition', new Date(year, 0, 20)).should.equal('start')
    await picker.calendar.read('rangePosition', new Date(year, 1, 9)).should.equal('end')
    await picker.calendar.read('selectedDays').should.have.length(21)

    await picker.pickRange(new Date(year, 0, 5), new Date(year, 1, 2))
    await picker.read('text').should.equal(`Jan 05, ${year} - Feb 02, ${year}`)
    await picker.calendar.read('rangePosition', new Date(year, 0, 5)).should.equal('start')
    await picker.calendar.read('rangePosition', new Date(year, 1, 2)).should.equal('end')

    // A range after the one it holds: the first press would only move its end.
    await picker.pickRange(new Date(year, 2, 1), new Date(year, 2, 5))
    await picker.read('text').should.equal(`Mar 01, ${year} - Mar 05, ${year}`)
    await picker.calendar.read('selectedDays').should.have.length(5)
    await a11yAudit()
  })
})
