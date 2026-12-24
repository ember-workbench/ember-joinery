import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness } from '@ember-joinery/test-support'
import CalendarBookedDates from 'docs-app/examples/calendar-booked-dates'

module('Example | calendar-booked-dates', function (hooks) {
  setupRenderingTest(hooks)

  test('the booked days are struck through and can’t be picked', async function () {
    await render(<template><CalendarBookedDates /></template>)
    const calendar = new CalendarHarness()
    const year = new Date().getFullYear()
    await calendar.read('caption').should.equal(`February ${year}`)
    await calendar.read('isSelected', new Date(year, 1, 3)).should.be.true()
    const booked = new Date(year, 1, 12)
    await calendar.read('isDisabled', booked).should.be.true()
    await calendar.read('disabledDays').should.have.length(15)
    await calendar
      .styleOf(calendar.button(booked), 'text-decoration-line')
      .should.equal('line-through')
    // opacity-100
    await calendar.styleOf(calendar.cell(booked), 'opacity').should.equal('1')
    await calendar.read('isDisabled', new Date(year, 1, 11)).should.be.false()
    await calendar.select(new Date(year, 1, 9))
    await calendar.read('isSelected', new Date(year, 1, 9)).should.be.true()
    await a11yAudit()
  })
})
