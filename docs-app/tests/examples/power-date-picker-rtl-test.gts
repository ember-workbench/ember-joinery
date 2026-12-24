import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import PowerDatePickerRtl from 'docs-app/examples/power-date-picker-rtl'
import { DatePicker } from 'docs-app/tests/helpers/harnesses/examples/power-date-picker-rtl'

module('Example | power-date-picker-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><PowerDatePickerRtl /></DirectionProvider>
      </template>,
    )
    const picker = new DatePicker('rtl')
    await picker.read('text').should.equal('اختر تاريخًا')
    // its placeholder names it
    await picker.read('label').should.equal('اختر تاريخًا')

    const button = await picker.boxOf('trigger')
    const chevron = await picker.boxOf('chevron')
    // the chevron is on the left
    await the(chevron.left < button.left + button.width / 2).should.be.true()

    await picker.open()
    const calendar = picker.calendar
    await calendar.read('label').should.equal('اختر تاريخًا')
    const today = calendar.focusedDay!
    await calendar.pressKey('ArrowLeft')
    await calendar.read('focusedDay').should.not.equal(today)
    await calendar.select(calendar.focusedDay!)
    await picker.read('isEmpty').should.be.false()
    await a11yAudit()
  })
})
