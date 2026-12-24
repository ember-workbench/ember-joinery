import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import ResizableDemo from 'docs-app/examples/resizable-demo'
import { GripResizable } from 'docs-app/tests/helpers/harnesses/examples/resizable-demo'

module('Example | resizable-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two panels side by side, the second split in two, each handle with a grip', async function () {
    await render(<template><ResizableDemo /></template>)
    const [outer, inner] = GripResizable.findAll()
    await outer!.read('orientation').should.equal('horizontal')
    await outer!.read('sizes').should.eql([50, 50])
    await inner!.read('orientation').should.equal('vertical')
    await inner!.read('sizes').should.eql([25, 75])
    for (const group of [outer!, inner!]) {
      // withHandle
      await group.locate(group.grip(0)).should.not.be.absent()
    }

    await outer!.press(0, 'ArrowRight')
    await outer!.read('sizes').should.eql([55, 45])
    await inner!.press(0, 'ArrowDown')
    await inner!.read('sizes').should.eql([30, 70])
    // each group resizes on its own
    await outer!.read('sizes').should.eql([55, 45])
    await a11yAudit()
  })
})
