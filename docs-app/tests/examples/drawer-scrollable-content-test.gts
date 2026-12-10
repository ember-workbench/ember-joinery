import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, tab, the } from '@ember-joinery/test-support'
import DrawerScrollableContent from 'docs-app/examples/drawer-scrollable-content'
import { ScrollableDrawer } from 'docs-app/tests/helpers/harnesses/examples/drawer-scrollable-content'

module('Example | drawer-scrollable-content', function (hooks) {
  setupRenderingTest(hooks)

  test('a drawer from the right whose text scrolls between its header and footer', async function () {
    await render(<template><DrawerScrollableContent /></template>)
    const drawer = new ScrollableDrawer()
    await drawer.textOf('trigger').should.equal('Scrollable Content')
    await drawer.open()
    await drawer.read('direction').should.equal('right')
    await drawer.read('label').should.equal('Move Goal')
    await drawer.read('descriptionText').should.equal('Set your daily activity goal.')
    drawer.finishAnimations()

    await drawer.read('paragraphs').should.have.length(10)
    // the text scrolls
    await drawer.read('scrolls').should.be.true()
    const footer = await drawer.boxOf('footerElement')
    const content = await drawer.boxOf('content')
    // the footer stays at the bottom
    await the(Math.round(footer.bottom)).should.equal(Math.round(content.bottom))
    // focus is on the drawer
    await drawer.isFocusedAt('content').should.be.true()
    await tab()
    // then the text, which a keyboard can scroll
    await drawer.isFocusedAt('scroller').should.be.true()
    await a11yAudit()

    await drawer
      .findAll(ButtonHarness)
      .find(button => button.text === 'Cancel')!
      .click()
    // Cancel closes it
    await drawer.read('isOpen').should.be.false()
    await drawer.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })
})
