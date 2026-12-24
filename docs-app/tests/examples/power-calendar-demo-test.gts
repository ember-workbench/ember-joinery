import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { toIsoDate } from '@ember-joinery/power-calendar'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import PowerCalendarDemo from 'docs-app/examples/power-calendar-demo'

module('Example | power-calendar-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('it opens on today, chosen, and a press chooses another day', async function () {
    await render(<template><PowerCalendarDemo /></template>)
    const calendar = new PowerCalendarHarness('demo')
    const today = toIsoDate(new Date())

    await calendar.read('today').should.equal(today)
    await calendar.read('selected').should.eql([today])
    // Tab lands on the chosen day
    await calendar.read('tabStop').should.equal(today)

    const other = calendar.days.find(day => day !== today)!
    await calendar.select(other)
    await calendar.read('selected').should.eql([other])

    await calendar.nextMonth()
    await calendar.read('shownMonth').should.not.equal(today.slice(0, 7))
    await a11yAudit()
  })
})
