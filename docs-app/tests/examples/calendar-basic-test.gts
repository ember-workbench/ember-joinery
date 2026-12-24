import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness } from '@ember-joinery/test-support'
import CalendarBasic from 'docs-app/examples/calendar-basic'

module('Example | calendar-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('it selects a day of its own, and lets it go', async function () {
    await render(<template><CalendarBasic /></template>)
    const calendar = new CalendarHarness()
    const today = new Date()
    await calendar.read('selectedDays').should.eql([])
    await calendar.classesOf().should.include('rounded-lg')
    await calendar.classesOf().should.include('border')
    await calendar.select(today)
    await calendar.read('isSelected', today).should.be.true()
    await calendar.select(today)
    await calendar.read('selectedDays').should.eql([])
    await a11yAudit()
  })
})
