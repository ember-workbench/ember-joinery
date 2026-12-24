import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DatePickerHarness, FieldHarness, the } from '@ember-joinery/test-support'
import DatePickerBasic from 'docs-app/examples/date-picker-basic'

const monthName = (date: Date) => new Intl.DateTimeFormat('en-US', { month: 'long' }).format(date)

module('Example | date-picker-basic', function (hooks) {
  setupRenderingTest(hooks)

  test('a labelled field whose button picks a day', async function () {
    await render(<template><DatePickerBasic /></template>)
    const field = new FieldHarness()
    const picker = new DatePickerHarness()
    await field.read('label').should.equal('Date')
    await the(field.labelElement?.getAttribute('for')).should.equal(picker.trigger.id)
    await picker.read('text').should.equal('Pick a date')
    await a11yAudit()

    const today = new Date()
    const day = new Date(today.getFullYear(), today.getMonth(), 2)
    await picker.pick(day)
    await picker.read('text').should.equal(`${monthName(day)} 2nd, ${day.getFullYear()}`)
    await picker.calendar.read('selected').should.eql([day])
    await picker.read('align').should.equal('start')
    await a11yAudit()
  })
})
