import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CalendarHarness, the } from '@ember-joinery/test-support'
import CalendarHijri from 'docs-app/examples/calendar-hijri'

module('Example | calendar-hijri', function (hooks) {
  setupRenderingTest(hooks)

  test('a Persian month, right to left, in Persian digits', async function () {
    await render(<template><CalendarHijri /></template>)
    const calendar = new CalendarHarness()
    await calendar.attributeOf('element', 'dir').should.equal('rtl')
    // Khordad 1404 starts on 22 May 2025
    await calendar.read('months').should.eql(['2025-05-22'])
    await the(calendar.caption.includes('خرداد')).should.be.true()
    await calendar.read('isSelected', '2025-06-12').should.be.true()
    // 22 Khordad
    await calendar.read('dayText', '2025-06-12').should.equal('۲۲')
    // the week starts on Saturday
    await the(calendar.weekdayLabels[0]).should.equal('شنبه')
    await calendar.previous()
    // Ordibehesht
    await calendar.read('months').should.eql(['2025-04-21'])
    await a11yAudit()
  })
})
