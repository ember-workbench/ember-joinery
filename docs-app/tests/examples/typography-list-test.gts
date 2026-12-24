import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyList from 'docs-app/examples/typography-list'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/typography-list'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-list', function (hooks) {
  setupRenderingTest(hooks)

  test('a bulleted list', async function () {
    await render(<template><TypographyList /></template>)
    const example = new Example()
    await example
      .read('itemTexts')
      .should.eql([
        '1st level of puns: 5 gold coins',
        '2nd level of jokes: 10 gold coins',
        '3rd level of one-liners : 20 gold coins',
      ])
    // list-disc
    await example.styleOf('list', 'list-style-type').should.equal('disc')
    // ml-6
    await example.styleOf('list', 'margin-left').should.equal('24px')
    // [&>li]:mt-2
    await example.styleOf('firstItem', 'margin-top').should.equal('8px')
    await a11yAudit()
  })
})
