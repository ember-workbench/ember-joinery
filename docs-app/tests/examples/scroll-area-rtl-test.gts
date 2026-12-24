import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import ScrollAreaRtl from 'docs-app/examples/scroll-area-rtl'
import { TagsArea } from 'docs-app/tests/helpers/harnesses/examples/scroll-area-rtl'

module('Example | scroll-area-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the scrollbar is on the left and the tags start at the right', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><ScrollAreaRtl /></DirectionProvider>
      </template>,
    )
    const tags = new TagsArea()
    await tags.textOf('heading').should.equal('العلامات')
    // one under each tag
    await tags.read('findAll', SeparatorHarness).should.have.length(50)

    const text = await tags.read('headingWords')
    const box = await tags.boxOf('heading')
    // its title starts at the right
    await the(box.right - text.right < text.left - box.left).should.be.true()

    await tags.hover()
    await tags.read('isScrollbarVisible').should.be.true()
    const bar = await tags.boxOf(tags.scrollbar())
    const area = await tags.boxOf()
    // the scrollbar is on the left
    await the(bar.left - area.left < area.right - bar.right).should.be.true()
    await tags.scrollTo({ top: tags.maxScrollTop })
    // the thumb follows
    await the(tags.thumbOffset() > 0).should.be.true()
    await a11yAudit()
  })
})
