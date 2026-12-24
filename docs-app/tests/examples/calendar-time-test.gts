import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, InputGroupHarness } from '@ember-joinery/test-support'
import CalendarWithTime from 'docs-app/examples/calendar-time'

module('Example | calendar-time', function (hooks) {
  setupRenderingTest(hooks)

  test('a calendar with start and end times below it', async function () {
    await render(<template><CalendarWithTime /></template>)
    const calendar = new CalendarHarness()
    const now = new Date()
    await calendar
      .read('isSelected', new Date(now.getFullYear(), now.getMonth(), 12))
      .should.be.true()
    const [start, end] = InputGroupHarness.findAll()
    await start!.read('value').should.equal('10:30:00')
    await start!.attributeOf('control', 'type').should.equal('time')
    await end!.read('value').should.equal('12:30:00')
    await start!.attributeOf('control', 'id').should.equal('time-from')
    await start!.read('label').should.equal('Start Time')
    await calendar.select(new Date(now.getFullYear(), now.getMonth(), 20))
    await calendar
      .read('isSelected', new Date(now.getFullYear(), now.getMonth(), 20))
      .should.be.true()
    await a11yAudit()
  })
})
