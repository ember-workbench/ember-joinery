import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import PowerCalendarDisabledDays from 'docs-app/examples/power-calendar-disabled-days'

module('Example | power-calendar-disabled-days', function (hooks) {
  setupRenderingTest(hooks)

  test('only weekdays from November 2nd to December 18th can be chosen', async function () {
    await render(<template><PowerCalendarDisabledDays /></template>)
    const shipsOn = new PowerCalendarHarness('ships-on')

    await shipsOn.read('label').should.equal('Ships on')
    await shipsOn.read('month').should.equal('November 2026')
    await shipsOn.read('selected').should.eql(['2026-11-18'])
    // before the first day, and a Sunday
    await shipsOn.read('isDayDisabled', '2026-11-01').should.be.true()
    // a Saturday
    await shipsOn.read('isDayDisabled', '2026-11-07').should.be.true()
    await shipsOn.read('isDayDisabled', '2026-11-02').should.be.false()
    // October is out of bounds
    await shipsOn.read('isPreviousDisabled').should.be.true()

    await shipsOn.select('2026-12-18')
    await shipsOn.read('selected').should.eql(['2026-12-18'])
    // after the last day
    await shipsOn.read('isDayDisabled', '2026-12-21').should.be.true()
    await shipsOn.read('isNextDisabled').should.be.true()

    await shipsOn.select('2026-12-18')
    // @required keeps it
    await shipsOn.read('selected').should.eql(['2026-12-18'])
    await a11yAudit()
  })
})
