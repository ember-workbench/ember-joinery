import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ItemGroupHarness, the } from '@ember-joinery/test-support'
import ItemHeader from 'docs-app/examples/item-header'
import { ModelItem } from 'docs-app/tests/helpers/harnesses/examples/item-header'

module('Example | item-header', function (hooks) {
  setupRenderingTest(hooks)

  test('three models in a grid, each with an image header', async function () {
    await render(<template><ItemHeader /></template>)
    const group = new ItemGroupHarness()
    // grid grid-cols-3
    await group.styleOf('element', 'display').should.equal('grid')
    const models = group.findAll(ModelItem)
    await the(models.map(model => model.title)).should.eql([
      'v0-1.5-sm',
      'v0-1.5-lg',
      'v0-2.0-mini',
    ])
    for (const model of models) {
      await model.attributeOf('image', 'alt').should.equal(model.title)
      const [width, height] = model.imageSize
      // `the image fills its column and stays square, not its 128px height (${width}×${height})`
      await the(width > 128 && Math.abs(width - height) <= 1).should.be.true()
      // the header takes a row of its own
      await model.styleOf('header', 'flex-basis').should.equal('100%')
    }
    await models[2]!.read('description').should.equal('Open Source model for everyone.')
    await a11yAudit()
  })
})
