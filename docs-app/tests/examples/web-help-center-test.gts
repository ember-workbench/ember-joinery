import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebHelpCenter from 'docs-app/examples/web-help-center'
import { Example } from 'docs-app/components/example'
import { Frame, HelpCenter } from 'docs-app/tests/helpers/harnesses/examples/web-help-center'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

/** Renders the example in its 375px frame, and gives the body of the frame's document. */
async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{800}} />
    </template>,
  )
  return new Frame().showPhone()
}

module('Example | web-help-center', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a header, a search, categories, articles and questions', async function () {
    await render(<template><WebHelpCenter /></template>)
    const shell = new HelpCenter()
    await shell.styleOf('header', 'position').should.equal('sticky')
    await shell.contact.read('text').should.equal('Contact support')
    // no sidebar
    await shell.read('has', 'sidebar').should.be.false()
    // a plain footer
    await shell.styleOf('footer', 'position').should.equal('static')
    await shell.read('title').should.equal('How can we help?')
    await shell.search.read('label').should.equal('Search the help center')
    await the(shell.categories.map(card => card.title)).should.eql([
      'Get started',
      'Account',
      'Billing',
      'Team',
      'Integrations',
      'Security',
    ])
    const [first, second] = await Promise.all(shell.categories.map(card => card.boxOf()))
    // a grid
    await the(first!.top).should.equal(second!.top)
    await shell.read('articles', 'popular').should.have.length(6)

    await shell.faq.read('itemValues').should.have.length(5)
    await shell.faq.read('openValues').should.eql([])
    await shell.faq.toggle(shell.faq.itemValues[1]!)
    await shell.faq.read('isShown', shell.faq.itemValues[1]!).should.be.true()

    await shell.search.fillIn('invoice')
    await shell
      .read('articles', 'results')
      .should.eql(['Download an invoice', 'Change the address on an invoice'])
    await shell.search.fillIn('zzz')
    await shell.textOf('results').should.equal('No article matches “zzz”.')
    await a11yAudit()
  })

  test('a category shows its articles in a page, with a breadcrumb and a back link', async function () {
    await render(<template><WebHelpCenter /></template>)
    const shell = new HelpCenter()
    await shell.pick('Billing')
    await shell.page.read('title').should.equal('Billing')
    // the one h1
    await shell.read('title').should.equal('Billing')
    await shell.breadcrumb.read('items').should.eql(['Help center', 'Billing'])
    await shell.breadcrumb.read('current').should.equal('Billing')
    // its articles
    await the(shell.pageArticles.length >= 5).should.be.true()
    await a11yAudit()

    await shell.breadcrumb.clickLink('Help center')
    await shell.read('title').should.equal('How can we help?')
    await shell.pick('Team')
    await shell.back.click()
    // back to the home screen
    await shell.read('title').should.equal('How can we help?')
    await a11yAudit()
  })

  test('on a phone: one column, and a category is a screen with a back button', async function () {
    const shell = new HelpCenter({ within: await phoneFrame('web-help-center') })
    const [first, second] = await Promise.all(shell.categories.map(card => card.boxOf()))
    // one column
    await the(first!.left).should.equal(second!.left)
    await the(second!.top > first!.top).should.be.true()

    await shell.pick('Account')
    await shell.page.read('title').should.equal('Account')
    // the back link is in the page's nav
    await shell.read('backInPageNav').should.be.true()
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => shell.backHeight >= 44)
    const back = await shell.back.boxOf()
    // a touch target
    await the(back.height >= 44).should.be.true()
    await shell.back.click()
    await shell.read('title').should.equal('How can we help?')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the product name is on the right of the header', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebHelpCenter /></DirectionProvider>
      </template>,
    )
    const shell = new HelpCenter()
    const name = await shell.boxOf('productName')
    const contact = await shell.contact.boxOf()
    await the(name.left >= contact.right).should.be.true()
    await a11yAudit()
  })

  test('glass: the header is a material', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebHelpCenter /></div>
      </template>,
    )
    const shell = new HelpCenter()
    await shell.styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the footer is content
    await shell.classesOf('footer').should.not.include('jn-material')
    shell.dropMaterial()
    // opaque
    await shell.styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-help-center | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('Contact support goes to the rail, and comes back without it', async function () {
    await render(<template><WebHelpCenter /></template>)
    const app = new HelpCenter()
    const header = new Region(() => app.header)
    await app.read('hasShellToolbar').should.be.true()
    // the app has no controls for the rail
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('itemNames').should.eql(['Contact support'])
    await header.read('buttons').should.eql([])
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.eql(['Contact support'])
  })
})
