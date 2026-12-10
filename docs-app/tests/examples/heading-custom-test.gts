import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import HeadingCustom from 'docs-app/examples/heading-custom'
import { OutlineHarness } from 'docs-app/tests/helpers/harnesses/examples/heading-custom'

module('Example | heading-custom', function (hooks) {
  setupRenderingTest(hooks)

  test('a heading of your own, on getSectionHeadingLevel', async function () {
    await render(
      <template>
        <div data-test-jn="outline"><HeadingCustom /></div>
      </template>,
    )
    await new OutlineHarness().read('headings').should.eql([
      { level: 1, text: 'hello there' },
      { level: 2, text: 'hello there' }, // one level down, in a section
    ])
    await a11yAudit()
  })
})
