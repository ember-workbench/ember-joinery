import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, CardHarness, the } from '@ember-joinery/test-support'
import CalendarWeekNumbers from 'docs-app/examples/calendar-week-numbers'

module('Example | calendar-week-numbers', function (hooks) {
  setupRenderingTest(hooks)

  test('a column of week numbers beside February', async function () {
    await render(<template><CalendarWeekNumbers /></template>)
    const calendar = new CalendarHarness()
    const year = new Date().getFullYear()
    await new CardHarness().read('exists').should.be.true()
    await calendar.read('caption').should.equal(`February ${year}`)
    await calendar.read('weekNumbers').should.have.length(calendar.cells.length / 7)
    await the(calendar.weekNumbers.every(number => /^\d\d$/.test(number))).should.be.true()
    await calendar.read('isSelected', new Date(year, 1, 3)).should.be.true()
    await a11yAudit()
  })
})
