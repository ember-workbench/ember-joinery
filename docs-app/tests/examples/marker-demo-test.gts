import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MarkerHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import MarkerDemo from 'docs-app/examples/marker-demo'

module('Example | marker-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('notes with icons, a thinking status, and a separator, in a thread', async function () {
    await render(<template><MarkerDemo /></template>)
    const markers = MarkerHarness.findAll()
    await the(markers.map(marker => marker.text)).should.eql([
      'Switched to a new branch',
      'Thinking...',
      'Conversation compacted',
      'Explored 4 files',
    ])
    await the(markers.map(marker => marker.variant)).should.eql([
      'default',
      'default',
      'separator',
      'default',
    ])
    await the(markers.map(marker => marker.hasIcon)).should.eql([true, true, false, true])
    // icons are decoration
    await markers[0]!.attributeOf('icon', 'aria-hidden').should.equal('true')

    const thinking = markers[1]!
    // announced as it changes
    await thinking.read('isStatus').should.be.true()
    await thinking.find(SpinnerHarness).read('exists').should.be.true()
    await thinking.classesOf('content').should.include('shimmer')
    // the shimmer animates
    await thinking.styleOf('content', 'animation-name').should.not.equal('none')
    await a11yAudit()
  })
})
