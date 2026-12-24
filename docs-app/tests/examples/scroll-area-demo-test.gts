import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { SeparatorHarness, the } from '@ember-joinery/test-support'
import ScrollAreaDemo from 'docs-app/examples/scroll-area-demo'
import { TagList } from 'docs-app/tests/helpers/harnesses/examples/scroll-area-demo'

module('Example | scroll-area-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('fifty tags, each over a separator, in a 288px area that scrolls', async function () {
    await render(<template><ScrollAreaDemo /></template>)
    const tags = new TagList()
    // h-72
    await tags.styleOf('element', 'height').should.equal('288px')
    // w-48
    await tags.styleOf('element', 'width').should.equal('192px')
    await tags.textOf('heading').should.equal('Tags')
    await tags.textOf('viewport').should.include('v1.2.0-beta.50')
    await tags.textOf('viewport').should.include('v1.2.0-beta.1')

    const separators = tags.findAll(SeparatorHarness)
    // one under each tag
    await the(separators).should.have.length(50)
    const [first] = separators
    // they only draw a line, as upstream’s
    await first!.read('isDecorative').should.be.true()
    await first!.read('orientation').should.equal('horizontal')
    // my-2
    await first!.styleOf('element', 'margin-top').should.equal('8px')
    await first!.styleOf('element', 'height').should.equal('1px')

    // no scrollbar until the pointer is over it
    await tags.read('scrollbar').should.be.null()
    await tags.hover()
    await tags.read('isScrollbarVisible').should.be.true()
    // the list is taller than the area
    await the(tags.maxScrollTop > 0).should.be.true()
    await tags.scrollTo({ top: tags.maxScrollTop })
    // the thumb follows
    await the(tags.thumbOffset() > 0).should.be.true()
    await a11yAudit()
  })
})
