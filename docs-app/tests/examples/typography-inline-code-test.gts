import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyInlineCode from 'docs-app/examples/typography-inline-code'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/typography-inline-code'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-inline-code', function (hooks) {
  setupRenderingTest(hooks)

  test('code in a monospace font, on a muted chip', async function () {
    await render(<template><TypographyInlineCode /></template>)
    const example = new Example()
    await example.textOf('code').should.equal('@radix-ui/react-alert-dialog')
    // font-mono
    await example.styleOf('code', 'font-family').should.match(/mono/i)
    // text-sm
    await example.styleOf('code', 'font-size').should.equal('14px')
    // font-semibold
    await example.styleOf('code', 'font-weight').should.equal('600')
    // rounded
    await example.styleOf('code', 'border-top-left-radius').should.equal('4px')
    // px-[0.3rem]
    await example.styleOf('code', 'padding-left').should.equal('4.8px')
    // bg-muted
    await example.styleOf('code', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    await a11yAudit()
  })
})
