import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  AvatarHarness,
  ButtonHarness,
  EmptyHarness,
  IconHarness,
  the,
} from '@ember-joinery/test-support'
import EmptyAvatarGroup from 'docs-app/examples/empty-avatar-group'

/**
 * Upstream draws an avatar's initials `--muted-foreground` on `--muted`, 4.34:1 in the default
 * theme, under the 4.5:1 WCAG AA asks of their 14px text (the Avatar page's Accessibility notes
 * say how an app can darken it). So the audit runs every rule but colour contrast over the whole
 * example, then colour contrast over all of it but the initials.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
}

module('Example | empty-avatar-group', function (hooks) {
  setupRenderingTest(hooks)

  test('three team avatars, overlapping and in grey, and an invite', async function () {
    await render(<template><EmptyAvatarGroup /></template>)
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('No Team Members')
    await empty.read('description').should.equal('Invite your team to collaborate on this project.')

    const avatars = empty.findAll(AvatarHarness)
    // each named by its image, or its initials if that fails
    await the(avatars.map(avatar => avatar.label)).should.eql(
      avatars.map((avatar, index) =>
        avatar.isLoaded
          ? ['@shadcn', '@maxleiter', '@evilrabbit'][index]!
          : ['CN', 'LR', 'ER'][index]!,
      ),
    )
    await the(avatars).should.have.length(3)
    for (const avatar of avatars) {
      // *:data-[slot=avatar]:size-12
      await avatar.styleOf('element', 'width').should.equal('48px')
      // *:data-[slot=avatar]:grayscale
      await avatar.styleOf('element', 'filter').should.equal('grayscale(1)')
      // *:data-[slot=avatar]:ring-2
      await avatar.styleOf('element', 'box-shadow').should.not.equal('none')
    }
    // -space-x-2: they overlap
    await avatars[0]!.styleOf('element', 'margin-inline-end').should.equal('-8px')

    const invite = empty.find(ButtonHarness)
    await invite.read('label').should.equal('Invite Members')
    await invite.read('size').should.equal('sm')
    await invite.find(IconHarness).read('isDecorative').should.be.true()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
