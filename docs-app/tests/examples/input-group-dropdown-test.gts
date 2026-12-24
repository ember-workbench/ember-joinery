import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InputGroupHarness, the } from '@ember-joinery/test-support'
import InputGroupDropdown from 'docs-app/examples/input-group-dropdown'
import { AddonMenu } from 'docs-app/tests/helpers/harnesses/examples/input-group-dropdown'

module('Example | input-group-dropdown', function (hooks) {
  setupRenderingTest(hooks)

  test('an inline-end button in each group opens a menu', async function () {
    await render(<template><InputGroupDropdown /></template>)
    const [file, search] = InputGroupHarness.findAll()
    await file!.read('placeholder').should.equal('Enter file name')
    await search!.read('placeholder').should.equal('Enter search query')
    const more = file!.find(AddonMenu)
    const searchIn = search!.find(AddonMenu)

    const moreButton = new ButtonHarness({ within: more.addon })
    // the addon's button is the trigger
    await more.read('trigger').should.equal(moreButton.element)
    await moreButton.read('label').should.equal('More')
    await moreButton.read('variant').should.equal('ghost')
    await moreButton.read('size').should.equal('icon-xs')
    await more.attributeOf('addon', 'data-align').should.equal('inline-end')
    // the addon pulls its button into its padding, as upstream has-[>button] does
    await more.styleOf('addon', 'margin-inline-end').should.equal('-4.8px')
    // order-last: after the input, though the menu around it comes after it too
    await more.styleOf('addon', 'order').should.equal('9999')

    const searchButton = new ButtonHarness({ within: searchIn.addon })
    await searchIn.read('trigger').should.equal(searchButton.element)
    await searchButton.read('label').should.equal('Search In...')
    // pr-1.5!
    await searchButton.styleOf('element', 'padding-right').should.equal('6px')
    await search!.styleOf('element', 'border-top-left-radius').should.equal('16px')
    await a11yAudit()

    await more.open()
    await more.read('align').should.equal('end')
    await more.read('items').should.eql(['Settings', 'Copy path', 'Open location'])
    await a11yAudit()
    await more.select('Copy path')
    await more.read('isOpen').should.be.false()

    await searchIn.openWithKeyboard()
    await searchIn.read('items').should.eql(['Documentation', 'Blog Posts', 'Changelog'])
    await searchIn.read('highlighted').should.equal('Documentation')
    // [--radius:0.95rem], as Tailwind writes it
    await the((await searchIn.styleOf('content', '--radius')).trim()).should.equal('.95rem')
    await a11yAudit()
    await searchIn.pressEscape()
    await searchButton.isFocusedAt().should.be.true()
  })
})
