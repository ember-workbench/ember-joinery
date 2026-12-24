import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { HeroHarness, the } from '@ember-joinery/test-support'
import HeroDemo from 'docs-app/examples/hero-demo'

module('Example | hero-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('a hero, sized by its classes to fit the preview', async function () {
    await render(<template><HeroDemo /></template>)
    const hero = new HeroHarness()
    await hero.textOf().should.include('Joinery')
    // its classes win over the viewport size
    await hero.read('fillsViewport').should.be.false()
    // h-80
    await the(hero.element.offsetHeight).should.equal(320)
    await hero.styleOf('element', 'position').should.equal('relative')
    await a11yAudit()
  })
})
