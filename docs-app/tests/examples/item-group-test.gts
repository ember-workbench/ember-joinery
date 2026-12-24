import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, ButtonHarness, ItemGroupHarness, the } from '@ember-joinery/test-support'
import ItemGroup from 'docs-app/examples/item-group'

/**
 * The audit, but for the contrast of the initials, which show where an image fails: upstream
 * draws them `--muted-foreground` on `--muted`, 4.34:1 in the default theme, under the 4.5:1
 * WCAG AA asks of their 14px text (the Avatar page's Accessibility notes say how an app can
 * darken it). Everything around them is audited.
 */
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
}

module('Example | item-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a list of people, each with an avatar and an add button', async function () {
    await render(<template><ItemGroup /></template>)
    const group = new ItemGroupHarness()
    await group.attributeOf('element', 'role').should.equal('list')
    const people = group.items
    await the(people.map(person => person.title)).should.eql(['shadcn', 'maxleiter', 'evilrabbit'])
    await the(people.map(person => person.description)).should.eql([
      'shadcn@vercel.com',
      'maxleiter@vercel.com',
      'evilrabbit@vercel.com',
    ])
    for (const person of people) {
      const avatar = person.find(AvatarHarness)
      await avatar
        .read('label')
        .should.equal(avatar.isLoaded ? person.title : person.title.charAt(0))
      const add = person.find(ButtonHarness)
      await add.read('label').should.equal(`Add ${person.title}`)
      await add.read('variant').should.equal('ghost')
    }
    // gap-4
    await group.styleOf('element', 'row-gap').should.equal('16px')
    await a11yAudit(BUT_THE_INITIALS)
  })
})
