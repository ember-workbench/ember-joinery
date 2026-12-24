import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, the } from '@ember-joinery/test-support'
import CalendarCaption from 'docs-app/examples/calendar-caption'

module('Example | calendar-caption', function (hooks) {
  setupRenderingTest(hooks)

  test('the month and year dropdowns pick the month shown', async function () {
    await render(<template><CalendarCaption /></template>)
    const calendar = new CalendarHarness()
    const year = new Date().getFullYear()
    await calendar.read('monthOptions').should.have.length(12)
    await the(calendar.yearOptions()[0]).should.equal(String(year - 100))
    await the(calendar.yearOptions().at(-1)).should.equal(String(year))
    await calendar.chooseMonth('Jun')
    await calendar.chooseYear(2000)
    await calendar.read('caption').should.equal('June 2000')
    await calendar.select('2000-06-15')
    await calendar.read('selectedDays').should.eql(['2000-06-15'])
    await a11yAudit()
  })
})
