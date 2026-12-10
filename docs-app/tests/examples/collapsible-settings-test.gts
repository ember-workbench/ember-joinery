import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CardHarness, CollapsibleHarness, InputHarness, the } from '@ember-joinery/test-support'
import CollapsibleSettings from 'docs-app/examples/collapsible-settings'
import { Toggle } from 'docs-app/tests/helpers/harnesses/examples/collapsible-settings'

module('Example | collapsible-settings', function (hooks) {
  setupRenderingTest(hooks)

  test('two radius fields in a small card, and a button that shows two more', async function () {
    await render(<template><CollapsibleSettings /></template>)
    const card = new CardHarness()
    await card.read('title').should.equal('Radius')
    await card.read('description').should.equal('Set the corner radius of the element.')
    await card.read('size').should.equal('sm')

    const settings = card.find(CollapsibleHarness)
    const toggle = settings.find(Toggle)
    // the outline icon Button is the trigger
    await settings.read('trigger').should.equal(toggle.element)
    await toggle.read('variant').should.equal('outline')
    await toggle.read('size').should.equal('icon')
    await toggle.read('label').should.equal('Toggle the radius settings')
    // the trigger controls the content
    await settings.read('controlsContent').should.be.true()
    // the other two fields start hidden
    await settings.read('isShown').should.be.false()

    const shown = InputHarness.findAll()
    // two inputs show, each named by its label
    await the(shown.map(input => input.label)).should.eql(['Radius X', 'Radius Y'])
    await the(shown.map(input => input.value)).should.eql(['0', '0'])
    const [x, y] = await Promise.all(shown.map(input => input.boxOf()))
    // two columns: side by side
    await the(Math.round(x!.top)).should.equal(Math.round(y!.top))
    // `a gap between them (${x!.right} < ${y!.left})`
    await the(x!.right < y!.left).should.be.true()
    const maximize = await toggle.read('iconMarkup')

    await settings.open()
    await settings.read('isOpen').should.be.true()
    await settings.read('isShown').should.be.true()
    const inputs = InputHarness.findAll()
    // two more, named the same way
    await the(inputs.map(input => input.label)).should.eql([
      'Radius X',
      'Radius Y',
      'Radius X',
      'Radius Y',
    ])
    await the(inputs.map(input => input.value)).should.eql(['0', '0', '0', '0'])
    const [, , xOpen, yOpen] = await Promise.all(inputs.map(input => input.boxOf()))
    // the other two fields take a row of their own
    await the(xOpen!.top > x!.bottom).should.be.true()
    // on the same columns
    await the(Math.round(xOpen!.left)).should.equal(Math.round(x!.left))
    await the(Math.round(yOpen!.left)).should.equal(Math.round(y!.left))
    // the icon turns to Minimize
    await toggle.read('iconMarkup').should.not.equal(maximize)
    await inputs[2]!.fillIn('8')
    await inputs[2]!.read('value').should.equal('8')

    await toggle.click()
    await settings.read('isOpen').should.be.false()
    await settings.read('isShown').should.be.false()
    // and back to Maximize
    await toggle.read('iconMarkup').should.equal(maximize)
    await a11yAudit()
  })
})
