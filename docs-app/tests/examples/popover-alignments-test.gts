import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PopoverHarness, the } from '@ember-joinery/test-support'
import PopoverAlignments from 'docs-app/examples/popover-alignments'

module('Example | popover-alignments', function (hooks) {
  setupRenderingTest(hooks)

  test('each popover lines up with its button’s start, centre or end', async function () {
    await render(<template><PopoverAlignments /></template>)
    const popovers = PopoverHarness.findAll()
    await the(popovers).should.have.length(3)

    const aligns = [
      ['start', 'Start'],
      ['center', 'Center'],
      ['end', 'End'],
    ] as const
    for (const [index, [align, label]] of aligns.entries()) {
      const popover = popovers[index]!
      await popover.open()
      await popover.read('align').should.equal(align)
      await popover.read('text').should.equal(`Aligned to ${align}`)
      // named by its button
      await popover.read('label').should.equal(label)
      for (const animation of popover.content!.getAnimations()) animation.finish()
      // w-40
      await popover.styleOf('content', 'width').should.equal('160px')
      const t = await popover.boxOf('trigger')
      const c = await popover.boxOf('content')
      const edge =
        align === 'start'
          ? c.left - t.left
          : align === 'end'
            ? c.right - t.right
            : c.left + c.width / 2 - (t.left + t.width / 2)
      // `aligned to ${align}`
      await the(Math.abs(edge) <= 1).should.be.true()
      await a11yAudit()
      await popover.close()
    }
  })
})
