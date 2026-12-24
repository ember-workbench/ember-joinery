import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SelectHarness } from '@ember-joinery/test-support'
import SelectScrollable from 'docs-app/examples/select-scrollable'

module('Example | select-scrollable', function (hooks) {
  setupRenderingTest(hooks)

  test('a long list of timezones scrolls, with typeahead to find one', async function () {
    await render(<template><SelectScrollable /></template>)
    const select = new SelectHarness()
    await select.read('valueText').should.equal('Select a timezone')
    await select.open()
    await select.read('options').should.have.length(27)
    await select
      .read('groups')
      .should.eql([
        'North America',
        'Europe & Africa',
        'Asia',
        'Australia & Pacific',
        'South America',
      ])
    await select.typeahead('Fiji')
    // typing finds Fiji Time
    await select.isFocusedAt(select.option('fjt')).should.be.true()
    await settled()
    // the options above it scroll up
    await select.read('canScrollUp').should.be.true()
    await select.pressKey('Enter')
    await select.read('valueText').should.equal('Fiji Time')
    await a11yAudit()
  })
})
