import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AvatarHarness,
  ButtonHarness,
  DropdownMenuHarness,
  ItemHarness,
  the,
} from '@ember-joinery/test-support'
import ItemDropdown from 'docs-app/examples/item-dropdown'

/**
 * Upstream draws the initials `--muted-foreground` on `--muted`, 4.34:1 in the default theme,
 * under the 4.5:1 WCAG AA asks of their 14px text (the Avatar page's Accessibility notes say
 * how an app can darken it). So the audit runs every rule but colour contrast over the whole
 * example, then colour contrast over all of it but the initials.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
  runOnly: ['color-contrast'],
}

module('Example | item-dropdown', function (hooks) {
  setupRenderingTest(hooks)

  test('each person is an item in a menu', async function () {
    await render(<template><ItemDropdown /></template>)
    const menu = new DropdownMenuHarness()
    const button = new ButtonHarness()
    // the button is the trigger
    await menu.read('trigger').should.equal(button.element)
    await button.read('variant').should.equal('outline')
    await button.read('label').should.equal('Select')

    await menu.open()
    // w-48
    await menu.styleOf('content', 'width').should.equal('192px')
    await menu.read('align').should.equal('end')
    await menu
      .read('items')
      .should.eql([
        'shadcn shadcn@vercel.com',
        'maxleiter maxleiter@vercel.com',
        'evilrabbit evilrabbit@vercel.com',
      ])

    const people = ItemHarness.findAll()
    await the(people.map(person => [person.title, person.description, person.size])).should.eql([
      ['shadcn', 'shadcn@vercel.com', 'xs'],
      ['maxleiter', 'maxleiter@vercel.com', 'xs'],
      ['evilrabbit', 'evilrabbit@vercel.com', 'xs'],
    ])
    for (const person of people) {
      const avatar = person.find(AvatarHarness)
      // render() waited for the image; opening the menu rendered it, so wait for it too.
      await the(avatar.isLoaded || avatar.isError || avatar.isLoading).should.be.true()
      // size-[--spacing(6.5)]
      await avatar.styleOf('element', 'width').should.equal('26px')
      if (avatar.isLoaded) await avatar.classesOf('image').should.include('grayscale')
      else await avatar.read('fallbackText').should.equal(person.title.charAt(0))
    }
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    await menu.select('maxleiter maxleiter@vercel.com')
    await menu.read('isOpen').should.be.false()
  })
})
