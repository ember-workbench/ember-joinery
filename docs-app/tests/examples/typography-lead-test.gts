import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyLead from 'docs-app/examples/typography-lead'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/typography-lead'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-lead', function (hooks) {
  setupRenderingTest(hooks)

  test('a large, muted introduction', async function () {
    await render(<template><TypographyLead /></template>)
    const example = new Example()
    await example.textOf('lead').should.include('A modal dialog that interrupts the user')
    // text-xl
    await example.styleOf('lead', 'font-size').should.equal('20px')
    // muted
    const color = await example.styleOf('element', 'color')
    await example.styleOf('lead', 'color').should.not.equal(color)
    await a11yAudit()
  })
})
