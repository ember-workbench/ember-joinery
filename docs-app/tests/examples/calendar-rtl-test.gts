import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { isoDate } from '@ember-joinery/primitives/calendar'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { CalendarHarness, the } from '@ember-joinery/test-support'
import CalendarRtl from 'docs-app/examples/calendar-rtl'

module('Example | calendar-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left, with the arrow keys flipped', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><CalendarRtl /></DirectionProvider>
      </template>,
    )
    const calendar = new CalendarHarness()
    const today = new Date()
    const month = new Intl.DateTimeFormat('ar-SA-u-ca-gregory-nu-latn', { month: 'long' }).format(
      today,
    )
    // the month in Arabic
    await the(calendar.caption.includes(month)).should.be.true()
    await calendar.read('isSelected', today).should.be.true()

    // Use two days in the shown month. The year dropdown limits navigation to this year.
    const first = new Date(today.getFullYear(), today.getMonth(), 1)
    const second = new Date(today.getFullYear(), today.getMonth(), 2)
    await calendar.focus(first)
    await calendar.press('ArrowLeft')
    await calendar.read('focusedDay').should.equal(isoDate(second))
    await calendar.press('ArrowRight')
    await calendar.read('focusedDay').should.equal(isoDate(first))
    await a11yAudit()
  })
})
