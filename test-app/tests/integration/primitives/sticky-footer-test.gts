import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { StickyFooter } from '@ember-joinery/primitives/sticky-footer'
import { StickyFooterHarness, the } from '@ember-joinery/test-support'
import {
  AppHarness,
  LayoutHarness,
} from 'test-app/tests/helpers/harnesses/primitives/sticky-footer'

class Content {
  @tracked paragraphs = 1
}

const range = (count: number) => Array.from({ length: count }, (_, i) => i + 1)

module('Integration | primitives | sticky-footer', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders the content and the footer, each in its own element', async function () {
    await render(
      <template>
        <StickyFooter @name="page">
          <:content>the content</:content>
          <:footer>the footer</:footer>
        </StickyFooter>
      </template>,
    )
    const layout = new LayoutHarness('page')
    await layout.attributeOf('element', 'data-jn-sticky-footer').should.not.be.null()
    await layout.textOf('content').should.equal('the content')
    await layout.attributeOf('content', 'data-jn-sticky-footer-content').should.not.be.null()
    await layout.textOf('footer').should.equal('the footer')
    await layout.attributeOf('footer', 'data-jn-sticky-footer-footer').should.not.be.null()
    // both in the grid
    await layout.attributeOf('container', 'data-jn-sticky-footer-container').should.equal('')
    await a11yAudit()
  })

  test('the footer is at the bottom with little content, and below the content with a lot', async function () {
    const content = new Content()
    await render(
      <template>
        <div style="height: 200px;">
          <StickyFooter>
            <:content>
              <main>
                {{#each (range content.paragraphs)}}
                  <p style="height: 60px; margin: 0;">A paragraph</p>
                {{/each}}
              </main>
            </:content>
            <:footer><footer style="height: 30px;">This is the footer</footer></:footer>
          </StickyFooter>
        </div>
      </template>,
    )
    const layout = new LayoutHarness()
    // the wrapper scrolls
    await layout.styleOf('element', 'overflow-y').should.equal('auto')
    // and fills its parent
    await the(layout.element.offsetHeight).should.equal(200)
    await layout.styleOf('container', 'display').should.equal('grid')

    await layout.read('overflows').should.be.false()
    // little content: the footer is at the bottom
    await layout.read('isFooterAtBottom').should.be.true()

    content.paragraphs = 6
    await settled()
    // a lot of content: it scrolls
    await layout.read('overflows').should.be.true()
    // the footer is below the content, out of view
    await layout.read('isFooterVisible').should.be.false()

    await layout.scrollToEnd()
    await layout.read('isFooterVisible').should.be.true()
    // and comes into view at the end
    await layout.read('isFooterAtBottom').should.be.true()

    await layout.scrollToTop()
    content.paragraphs = 1
    await settled()
    // back at the bottom
    await layout.read('isFooterAtBottom').should.be.true()
    await a11yAudit()
  })

  test('it is a wrapper: parts inside it belong to the component around it', async function () {
    await render(
      <template>
        <div data-test-jn="app">
          <StickyFooter>
            <:content><p data-test-jn-part="body">Body</p></:content>
            <:footer><p data-test-jn-part="credits">Credits</p></:footer>
          </StickyFooter>
        </div>
      </template>,
    )
    const app = new AppHarness()
    await app.textOf(app.part('body')).should.equal('Body')
    await app.textOf(app.part('credits')).should.equal('Credits')
    await app.find(StickyFooterHarness).read('exists').should.be.true()
    await a11yAudit()
  })

  test('app CSS wins over its rules', async function () {
    await render(
      <template>
        <style>
          .hidden-overflow {
            overflow: hidden;
          }
        </style>
        <StickyFooter class="hidden-overflow">
          <:content>content</:content>
          <:footer>footer</:footer>
        </StickyFooter>
      </template>,
    )
    const layout = new StickyFooterHarness()
    await layout.styleOf('element', 'overflow-y').should.equal('hidden')
    await a11yAudit()
  })
})
