import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import RadioGroupHeadless from 'docs-app/examples/radio-group-headless'
import { DrinkGroup } from 'docs-app/tests/helpers/harnesses/examples/radio-group-headless'

module('Example | radio-group-headless', function (hooks) {
  setupRenderingTest(hooks)

  test('a radio group with styles of its own, named by its label', async function () {
    await render(<template><RadioGroupHeadless /></template>)
    const drink = new DrinkGroup()

    await drink.read('label').should.equal('Drink')
    await drink.read('options').should.eql(['coffee', 'tea', 'water'])
    await drink.read('value').should.equal('tea')
    await drink.locate(drink.indicator('tea')).should.not.be.absent()

    await drink.focus('tea')
    await drink.press('ArrowDown')
    await drink.read('value').should.equal('water')
    await drink.locate(drink.indicator('tea')).should.be.absent()
    await drink.choose('coffee')
    await drink.read('value').should.equal('coffee')
    await a11yAudit()
  })
})
