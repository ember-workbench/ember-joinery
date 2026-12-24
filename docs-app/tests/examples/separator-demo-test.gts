import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, SeparatorHarness } from '@ember-joinery/test-support'
import SeparatorDemo from 'docs-app/examples/separator-demo'

/** The rendered example as a whole. */
class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }
}

/** The separator, with the column it is in. */
class Separator extends SeparatorHarness {
  get column(): HTMLElement | null {
    return this.element.parentElement
  }
}

module('Example | separator-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a line between a heading and its text, which assistive technology skips', async function () {
    await render(<template><SeparatorDemo /></template>)
    const separator = new Separator()
    await separator.read('orientation').should.equal('horizontal')
    await separator.read('isDecorative').should.be.true()
    await separator.styleOf('element', 'height').should.equal('1px')
    const column = await separator.styleOf('column', 'width')
    // the full width of the column
    await separator.styleOf('element', 'width').should.equal(column)
    await new Example().textOf().should.include('The Foundation for your Design System')
    await a11yAudit()
  })
})
