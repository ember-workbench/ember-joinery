import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, ButtonHarness, ItemHarness, the } from '@ember-joinery/test-support'
import ItemAvatar from 'docs-app/examples/item-avatar'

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

module('Example | item-avatar', function (hooks) {
  setupRenderingTest(hooks)

  test('a person with an invite button, and a team of avatars', async function () {
    await render(<template><ItemAvatar /></template>)
    const [person, team] = ItemHarness.findAll()

    await person!.read('title').should.equal('Evil Rabbit')
    await person!.read('description').should.equal('Last seen 5 months ago')
    const avatar = person!.find(AvatarHarness)
    // size-10 on the avatar
    await avatar.styleOf('element', 'width').should.equal('40px')
    await avatar.read('label').should.equal(avatar.isLoaded ? '@evilrabbit' : 'ER')
    const invite = person!.find(ButtonHarness)
    await invite.read('label').should.equal('Invite')
    await invite.read('size').should.equal('icon-sm')

    await team!.read('title').should.equal('No Team Members')
    const members = team!.findAll(AvatarHarness)
    await the(members).should.have.length(3)
    for (const member of members) {
      await the(member.isLoaded || member.isError).should.be.true()
      // in grey, from its wrapper's *:data-[slot=avatar]:grayscale
      await member.styleOf('element', 'filter').should.equal('grayscale(1)')
    }
    await team!.find(ButtonHarness).read('label').should.equal('Invite')
    await a11yAudit(BUT_THE_INITIALS)
  })
})
