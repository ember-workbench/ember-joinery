import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness, pressKey } from '@ember-joinery/test-support'
import DatePickerRtl from 'docs-app/examples/date-picker-rtl'

const arabic = (date: Date, options: Intl.DateTimeFormatOptions) =>
  new Intl.DateTimeFormat('ar-SA-u-ca-gregory-nu-latn', options).format(date)

module('Example | date-picker-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left: the calendar starts on the right and the arrow keys flip', async function () {
    await render(<template><DatePickerRtl /></template>)
    const picker = new DatePickerHarness()
    await picker.read('text').should.equal('اختر تاريخًا')
    await picker.attributeOf('trigger', 'data-empty').should.equal('true')
    await picker.styleOf('trigger', 'direction').should.equal('rtl')
    await a11yAudit()

    await picker.open()
    const today = new Date()
    await picker.styleOf('content', 'direction').should.equal('rtl')
    // Arabic names, Latin digits
    await picker.calendar
      .read('caption')
      .should.equal(arabic(today, { month: 'long', year: 'numeric' }))

    const day = new Date(today.getFullYear(), today.getMonth(), 10)
    await picker.calendar.focus(day)
    await pressKey('ArrowLeft')
    // left is the next day
    await picker.calendar
      .read('focusedDay')
      .should.equal(`${day.getFullYear()}-${String(day.getMonth() + 1).padStart(2, '0')}-11`)

    await picker.pick(day)
    const month = arabic(day, { month: 'long' })
    // date-fns' arSA PPP: the month, then the day, a comma and the year
    await picker.read('text').should.equal(`${month} 10, ${day.getFullYear()}`)
    await picker.attributeOf('trigger', 'data-empty').should.equal('false')
    await a11yAudit()
  })
})
