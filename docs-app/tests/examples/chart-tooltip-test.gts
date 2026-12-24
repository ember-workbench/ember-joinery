import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ChartTooltipHarness } from '@ember-joinery/chart/test-support'
import ChartTooltip from 'docs-app/examples/chart-tooltip'

module('Example | chart-tooltip', function (hooks) {
  setupRenderingTest(hooks)

  test("the tooltip's label, names and indicators", async function () {
    await render(<template><ChartTooltip /></template>)
    const [label, name, line, dot] = ChartTooltipHarness.findAll()
    await label!.read('label').should.equal('Page Views')
    await label!.read('names').should.eql(['Desktop', 'Mobile'])
    await label!.read('entryValues').should.eql(['186', '80'])
    await label!.read('indicator').should.equal('dot')

    // hideLabel
    await name!.read('label').should.be.null()
    await name!.read('indicator').should.equal('dashed')
    await name!.read('names').should.eql(['Chrome', 'Firefox'])

    await line!.read('indicator').should.equal('line')
    // one entry and a line: the label nests beside it
    await line!.read('label').should.equal('Page Views')
    await line!.read('entryValues').should.eql(['12,486'])

    await dot!.read('label').should.be.null()
    const indicator = dot!.items[0]!.indicator
    await dot!.styleOf(indicator, 'width').should.equal('10px')
    await dot!.styleOf(indicator, 'height').should.equal('10px')
    await a11yAudit()
  })
})
