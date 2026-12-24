import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, DatePickerHarness } from '@ember-joinery/test-support'
import DatePickerDemo from 'docs-app/examples/date-picker-demo'

const caption = (date: Date) =>
  new Intl.DateTimeFormat('en-US', { month: 'long', year: 'numeric' }).format(date)
const monthName = (date: Date) => new Intl.DateTimeFormat('en-US', { month: 'long' }).format(date)

module('Example | date-picker-demo', function (hooks) {
  setupRenderingTest(hooks)

  test("an outline button opens a calendar at its start; the day picked shows as date-fns' PPP", async function () {
    await render(<template><DatePickerDemo /></template>)
    const picker = new DatePickerHarness()
    const button = new ButtonHarness()
    await button.read('variant').should.equal('outline')
    await picker.read('text').should.equal('Pick a date')
    // which greys the placeholder
    await picker.attributeOf('trigger', 'data-empty').should.equal('true')
    await a11yAudit()

    await picker.open()
    const today = new Date()
    await picker.read('align').should.equal('start')
    // today's month
    await picker.calendar.read('caption').should.equal(caption(today))

    const year = today.getFullYear()
    const month = today.getMonth()
    const name = monthName(today)
    await picker.pick(new Date(year, month, 1))
    await picker.read('text').should.equal(`${name} 1st, ${year}`)
    await picker.attributeOf('trigger', 'data-empty').should.equal('false')
    // it stays open, as upstream’s does
    await picker.read('isOpen').should.be.true()
    await picker.pick(new Date(year, month, 22))
    await picker.read('text').should.equal(`${name} 22nd, ${year}`)
    await picker.pick(new Date(year, month, 13))
    await picker.read('text').should.equal(`${name} 13th, ${year}`)
    await picker.pick(new Date(year, month, 3))
    await picker.read('text').should.equal(`${name} 3rd, ${year}`)
    await a11yAudit()

    await picker.pressEscape()
    await picker.read('isOpen').should.be.false()
    await button.read('isFocused').should.be.true()
  })
})
