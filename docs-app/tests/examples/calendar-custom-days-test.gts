import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, the } from '@ember-joinery/test-support'
import CalendarCustomDays from 'docs-app/examples/calendar-custom-days'

module('Example | calendar-custom-days', function (hooks) {
  setupRenderingTest(hooks)

  test('each day of the month shows its price, and its name says it', async function () {
    await render(<template><CalendarCustomDays /></template>)
    const calendar = new CalendarHarness()
    const year = new Date().getFullYear()
    const monday = new Date(
      year,
      11,
      [1, 2, 3, 4, 5, 6, 7].find(d => new Date(year, 11, d).getDay() === 1)!,
    )
    const saturday = new Date(year, 11, monday.getDate() + 5)
    await calendar.read('caption').should.equal(`December ${year}`)
    await calendar.read('dayText', monday).should.equal(`${monday.getDate()} $100`)
    await calendar.read('dayText', saturday).should.equal(`${saturday.getDate()} $120`)
    await the(calendar.dayLabel(monday).startsWith(`${monday.getDate()} $100, `)).should.be.true()
    await calendar.read('rangePosition', new Date(year, 11, 8)).should.equal('start')
    await calendar.read('rangePosition', new Date(year, 11, 18)).should.equal('end')
    await the(calendar.monthOptions()[0]).should.equal(
      new Date(year, 0, 1).toLocaleString('default', { month: 'long' }),
    )
    await a11yAudit()
  })
})
