import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PowerCalendarHarness } from '@ember-joinery/power-calendar/test-support'
import PowerCalendarRangeDemo from 'docs-app/examples/power-calendar-range-demo'

module('Example | power-calendar-range-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a stay is its first night to its last', async function () {
    await render(<template><PowerCalendarRangeDemo /></template>)
    const stay = new PowerCalendarHarness('stay')

    await stay.read('kind').should.equal('range')
    await stay.read('label').should.equal('Stay')
    await stay
      .read('selected')
      .should.eql(['2026-11-12', '2026-11-13', '2026-11-14', '2026-11-15', '2026-11-16'])
    await stay.attributeOf(stay.day('2026-11-12'), 'data-range-start').should.equal('true')
    await stay.attributeOf(stay.day('2026-11-14'), 'data-range-middle').should.equal('true')
    await stay.attributeOf(stay.day('2026-11-16'), 'data-range-end').should.equal('true')

    await stay.selectRange('2026-11-24', '2026-11-20')
    await stay
      .read('selected')
      .should.eql(['2026-11-20', '2026-11-21', '2026-11-22', '2026-11-23', '2026-11-24'])
    await a11yAudit()
  })
})
