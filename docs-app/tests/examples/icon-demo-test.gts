import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness } from '@ember-joinery/test-support'
import IconDemo from 'docs-app/examples/icon-demo'

module('Example | icon-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('lucide icons, decorative unless they have a label', async function () {
    await render(<template><IconDemo /></template>)
    const [search, bell, heart, trash] = IconHarness.findAll()

    await search!.read('isDecorative').should.be.true()
    await search!.attributeOf('element', 'width').should.equal('24')
    await bell!.attributeOf('element', 'width').should.equal('32')
    await bell!.attributeOf('element', 'height').should.equal('32')
    await heart!.attributeOf('element', 'stroke-width').should.equal('1.5')
    await trash!.read('isDecorative').should.be.false()
    await trash!.read('label').should.equal('Trash')
    await trash!.attributeOf('element', 'role').should.equal('img')
    await a11yAudit()
  })
})
