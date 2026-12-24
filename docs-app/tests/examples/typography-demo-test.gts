import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyDemo from 'docs-app/examples/typography-demo'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/typography-demo'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('the story, with every style on the page', async function () {
    await render(<template><TypographyDemo /></template>)
    const example = new Example()
    // one outline, in order
    await example
      .read('outline')
      .should.eql([
        'H1 Taxing Laughter: The Joke Tax Chronicles',
        "H2 The King's Plan",
        'H3 The Joke Tax',
        "H3 Jokester's Revolt",
        "H3 The People's Rebellion",
      ])
    // the lead is text-xl
    await example.styleOf('lead', 'font-size').should.equal('20px')
    // mt-6 after the title
    await example.styleOf('lead', 'margin-top').should.equal('24px')

    // The link's text runs into the colon after it, with no space inside the link.
    await example
      .textOf('plan')
      .should.equal(
        'The king thought long and hard, and finally came up with a brilliant plan: he would tax the jokes in the kingdom.',
      )
    await example.textOf('link').should.equal('a brilliant plan')
    await example.styleOf('link', 'text-decoration-line').should.equal('underline')
    // font-medium
    await example.styleOf('link', 'font-weight').should.equal('500')

    await example.styleOf('quote', 'font-style').should.equal('italic')
    await example.read('listItems').should.have.length(3)
    await example.read('tableRows').should.have.length(3)
    await example.styleOf('firstH2', 'border-bottom-width').should.equal('1px')
    await a11yAudit()
  })
})
