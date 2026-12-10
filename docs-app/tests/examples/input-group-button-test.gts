import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Check, Copy } from 'lucide'
import { ButtonHarness, InputGroupHarness, PopoverHarness, the } from '@ember-joinery/test-support'
import InputGroupButtonExample from 'docs-app/examples/input-group-button'
import { IconButton } from 'docs-app/tests/helpers/harnesses/examples/input-group-button'

type IconElement = [tag: string, attributes: Record<string, string>]

/** The `d` of the first path a lucide icon draws: Copy's and Check's differ there. */
function firstPath(icon: unknown): string {
  const [, , elements] = icon as [string, object, IconElement[]]
  return elements.find(([tag]) => tag === 'path')![1]['d']!
}

module('Example | input-group-button', function (hooks) {
  setupRenderingTest(hooks)

  // A test browser's clipboard needs the page focused and a permission granted, so the copy
  // button writes to one of the test's own.
  let copied: string[] = []
  hooks.beforeEach(function () {
    copied = []
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    })
  })
  hooks.afterEach(function () {
    delete (navigator as { clipboard?: unknown }).clipboard
  })

  test('a copy button, a favourite toggle, a popover on an addon and a search button', async function () {
    await render(<template><InputGroupButtonExample /></template>)
    const [link, secure, search] = InputGroupHarness.findAll()

    // Copy: an icon button that shows a check once it has copied the link.
    await link!.read('placeholder').should.equal('https://x.com/shadcn')
    await link!.attributeOf('control', 'readonly').should.not.be.null()
    const copy = link!.find(IconButton)
    await copy.read('label').should.equal('Copy')
    await copy.read('size').should.equal('icon-xs')
    await copy.read('iconPath').should.equal(firstPath(Copy))
    await copy.click()
    await the(copied).should.eql(['https://x.com/shadcn'])
    // the check shows once it has copied
    await copy.read('iconPath').should.equal(firstPath(Check))

    // The secure group: rounded all the way, an info button that opens a popover, the scheme.
    await secure!.styleOf('element', 'border-top-left-radius').should.equal('9999px')
    // the popover's addon aside
    await secure!.read('aligns').should.eql(['inline-start', 'inline-end'])
    await secure!.read('addonText', 'inline-start').should.equal('https://')
    await secure!.read('label').should.equal('URL')

    const popover = secure!.find(PopoverHarness)
    // the addon is the trigger
    await popover.attributeOf('trigger', 'data-slot').should.equal('input-group-addon')
    await popover.attributeOf('trigger', 'data-align').should.equal('inline-start')
    const info = popover.find(ButtonHarness)
    await info.read('label').should.equal('Info')
    await info.read('variant').should.equal('secondary')
    await popover.read('isOpen').should.be.false()
    await info.click()
    // a click on its button opens it
    await popover.read('isOpen').should.be.true()
    await popover
      .read('text')
      .should.equal(
        'Your connection is not secure. You should not enter any sensitive information on this site.',
      )
    await popover.read('align').should.equal('start')
    await a11yAudit()
    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()

    const favorite = secure!.findAll(IconButton).find(button => button.label === 'Favorite')!
    await favorite.attributeOf('icon', 'data-favorite').should.equal('false')
    await favorite.click()
    await favorite.attributeOf('icon', 'data-favorite').should.equal('true')
    // a favourite star is filled
    await favorite.styleOf('icon', 'fill').should.not.equal('none')
    await favorite.click()
    await favorite.attributeOf('icon', 'data-favorite').should.equal('false')
    await favorite.styleOf('icon', 'fill').should.equal('none')

    // Search: a text button at the end.
    await search!.read('placeholder').should.equal('Type to search...')
    const go = search!.find(ButtonHarness)
    await go.read('label').should.equal('Search')
    await go.read('variant').should.equal('secondary')
    await a11yAudit()
  })
})
