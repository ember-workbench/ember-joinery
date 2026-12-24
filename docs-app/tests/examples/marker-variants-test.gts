import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness } from '@ember-joinery/test-support'
import MarkerVariants from 'docs-app/examples/marker-variants'

module('Example | marker-variants', function (hooks) {
  setupRenderingTest(hooks)

  test('an inline marker, a separator with a line each side, and a bordered row', async function () {
    await render(<template><MarkerVariants /></template>)
    const [inline, separator, border] = MarkerHarness.findAll()
    await inline!.read('variant').should.equal('default')
    await inline!.read('text').should.equal('A default marker for inline notes.')

    await separator!.read('variant').should.equal('separator')
    await separator!.styleOf('element', 'height', '::before').should.equal('1px')
    await separator!.styleOf('element', 'height', '::after').should.equal('1px')
    await separator!.styleOf('content', 'text-align').should.equal('center')
    // its label is read as text, without a role
    await separator!.read('role').should.be.null()

    await border!.read('variant').should.equal('border')
    await border!.styleOf('element', 'border-bottom-width').should.equal('1px')
    await a11yAudit()
  })
})
