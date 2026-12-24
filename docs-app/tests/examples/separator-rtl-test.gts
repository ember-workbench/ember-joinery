import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Harness, SeparatorHarness } from '@ember-joinery/test-support'
import SeparatorRtl from 'docs-app/examples/separator-rtl'

/** The separator, with the column that it is in. */
class ColumnSeparator extends SeparatorHarness {
  /** The column around the separator. */
  get column(): HTMLElement {
    return this.element.parentElement!
  }
}

/** The test's root element. */
class Page extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }
}

module('Example | separator-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, the line still spans the column, and the text starts on the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><SeparatorRtl /></DirectionProvider>
      </template>,
    )
    const separator = new ColumnSeparator()
    await separator
      .styleOf('element', 'width')
      .should.equal(await separator.styleOf('column', 'width'))
    await separator.styleOf('column', 'direction').should.equal('rtl')
    await new Page().textOf().should.include('الأساس لنظام التصميم الخاص بك')
    await a11yAudit()
  })
})
