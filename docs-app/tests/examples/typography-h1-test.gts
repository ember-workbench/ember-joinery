import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import TypographyH1 from 'docs-app/examples/typography-h1'
import { Example } from 'docs-app/tests/helpers/harnesses/examples/typography-h1'

// Typography is upstream's own markup, styled with utility classes; there is no component, so
// the test reads the elements and the styles the classes give them.

module('Example | typography-h1', function (hooks) {
  setupRenderingTest(hooks)

  test('a centred, extra-bold page title', async function () {
    await render(<template><TypographyH1 /></template>)
    const example = new Example()
    await example.textOf('heading').should.equal('Taxing Laughter: The Joke Tax Chronicles')
    // text-4xl
    await example.styleOf('heading', 'font-size').should.equal('36px')
    // font-extrabold
    await example.styleOf('heading', 'font-weight').should.equal('800')
    await example.styleOf('heading', 'text-align').should.equal('center')
    // tracking-tight
    await example.styleOf('heading', 'letter-spacing').should.equal('-0.9px')
    // text-balance
    await example.styleOf('heading', 'text-wrap-style').should.equal('balance')
    // scroll-m-20
    await example.styleOf('heading', 'scroll-margin-top').should.equal('80px')
    await a11yAudit()
  })
})
