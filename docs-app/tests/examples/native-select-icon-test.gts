import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { IconHarness } from '@ember-joinery/test-support'
import NativeSelectIcon from 'docs-app/examples/native-select-icon'
import { SortSelect } from 'docs-app/tests/helpers/harnesses/examples/native-select-icon'

module('Example | native-select-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('the chevron replaced with chevrons-up-down, still decorative', async function () {
    await render(<template><NativeSelectIcon /></template>)
    const sort = new SortSelect()

    await sort.read('label').should.equal('Sort by')
    // two chevrons
    await sort.read('iconPaths').should.have.length(2)
    await sort.find(IconHarness).read('isDecorative').should.be.true()
    // sized as the chevron is
    await sort.styleOf('icon', 'width').should.equal('16px')
    await sort.select('popular')
    await sort.read('selectedText').should.equal('Most popular')
    await a11yAudit()
  })
})
