import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness, FieldHarness, the } from '@ember-joinery/test-support'
import DatePickerDob from 'docs-app/examples/date-picker-dob'

module('Example | date-picker-dob', function (hooks) {
  setupRenderingTest(hooks)

  test('month and year dropdowns go back years; a pick closes it and shows the date', async function () {
    await render(<template><DatePickerDob /></template>)
    const field = new FieldHarness()
    const picker = new DatePickerHarness()
    await field.read('label').should.equal('Date of birth')
    await picker.read('text').should.equal('Select date')
    await a11yAudit()

    await picker.open()
    // a month dropdown
    await the(Boolean(picker.calendar.monthDropdown())).should.be.true()
    // a year dropdown
    await the(Boolean(picker.calendar.yearDropdown())).should.be.true()
    await a11yAudit()

    const birthday = new Date(1990, 4, 15)
    await picker.pick(birthday)
    // a pick closes it
    await picker.read('isOpen').should.be.false()
    await picker.read('text').should.equal(birthday.toLocaleDateString())
    // focus goes back to the button
    await picker.isFocusedAt('trigger').should.be.true()

    await picker.open()
    // it opens on the month picked
    await picker.calendar.read('months').should.eql(['1990-05-01'])
    await picker.calendar.read('isSelected', birthday).should.be.true()
    await a11yAudit()
  })
})
