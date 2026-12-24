import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness } from '@ember-joinery/test-support'
import CalendarDemo from 'docs-app/examples/calendar-demo'

const caption = (date: Date) =>
  new Intl.DateTimeFormat('en-US', { month: 'long', year: 'numeric' }).format(date)

module('Example | calendar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('today is selected; another press selects that day, and the dropdowns change the month', async function () {
    await render(<template><CalendarDemo /></template>)
    const calendar = new CalendarHarness()
    const today = new Date()
    await calendar.read('caption').should.equal(caption(today))
    await calendar.read('isSelected', today).should.be.true()
    await calendar.read('isToday', today).should.be.true()

    const other = new Date(today.getFullYear(), today.getMonth(), today.getDate() === 10 ? 11 : 10)
    await calendar.select(other)
    await calendar.read('isSelected', other).should.be.true()
    await calendar.read('isSelected', today).should.be.false()

    await calendar.chooseMonth(0)
    await calendar.chooseYear(today.getFullYear() - 1)
    await calendar.read('caption').should.equal(`January ${today.getFullYear() - 1}`)
    await a11yAudit()
  })
})
