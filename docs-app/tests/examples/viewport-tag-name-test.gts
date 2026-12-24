import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Harness, scrollIntoView, the } from '@ember-joinery/test-support'
import ViewportTagName from 'docs-app/examples/viewport-tag-name'

class TaggedHarness extends Harness {
  static component = 'tagged'

  get placeholder() {
    return this.part('placeholder')
  }

  get content() {
    return this.queryPart('content')
  }
}

module('Example | viewport-tag-name', function (hooks) {
  setupRenderingTest(hooks)

  test('the placeholder is a section, around the content once it is in view', async function () {
    await render(<template><ViewportTagName /></template>)
    const tagged = new TaggedHarness()
    await the(tagged.placeholder.tagName).should.equal('SECTION')
    await the(tagged.placeholder.getAttribute('aria-label')).should.equal('Wrapped content')

    await scrollIntoView(tagged.placeholder)
    // the content, inside the section
    await the(tagged.placeholder.contains(tagged.content)).should.be.true()
    await the(
      tagged.content!.textContent!.includes('Content wrapped in a section element'),
    ).should.be.true()
    await a11yAudit()
  })
})
