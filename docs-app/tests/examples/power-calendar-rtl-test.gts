import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import PowerCalendarRtl from 'docs-app/examples/power-calendar-rtl'

module('Example | power-calendar-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left, the arrow keys flip', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><PowerCalendarRtl /></DirectionProvider>
      </template>,
    )
    const calendar = new PowerCalendarHarness('rtl')

    await calendar.read('label').should.equal('اختر تاريخًا')
    await calendar.attributeOf('previousButton', 'aria-label').should.equal('الشهر السابق')
    await calendar.attributeOf('nextButton', 'aria-label').should.equal('الشهر التالي')
    await calendar
      .read('month')
      .should.equal(
        new Intl.DateTimeFormat('ar', { month: 'long', year: 'numeric' }).format(
          new Date(2026, 2, 4),
        ),
      )
    // the previous month is on the right
    await the(
      (await calendar.boxOf('previousButton')).left > (await calendar.boxOf('nextButton')).left,
    ).should.be.true()

    await calendar.focusDay('2026-03-04')
    await calendar.pressKey('ArrowLeft')
    // left moves forward
    await calendar.read('focusedDay').should.equal('2026-03-05')
    await calendar.select('2026-03-05')
    await calendar.read('selected').should.eql(['2026-03-05'])
    await a11yAudit()
  })
})
