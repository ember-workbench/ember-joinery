import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, ButtonHarness, EmptyHarness } from '@ember-joinery/test-support'
import EmptyAvatar from 'docs-app/examples/empty-avatar'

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

module('Example | empty-avatar', function (hooks) {
  setupRenderingTest(hooks)

  test('an offline user’s avatar, in grey, with a message to leave', async function () {
    await render(<template><EmptyAvatar /></template>)
    const empty = new EmptyHarness()
    await empty.read('title').should.equal('User Offline')
    await empty
      .read('description')
      .should.equal(
        'This user is currently offline. You can leave a message to notify them or try again later.',
      )
    await empty.read('mediaVariant').should.equal('default')

    const avatar = empty.find(AvatarHarness)
    // size-12
    await avatar.styleOf('element', 'width').should.equal('48px')
    await avatar.styleOf('element', 'height').should.equal('48px')
    if (avatar.isLoaded) {
      await avatar.read('label').should.equal('@shadcn')
      await avatar.classesOf('image').should.include('grayscale')
    } else {
      // no network: the image failed
      await avatar.read('isError').should.be.true()
      await avatar.read('fallbackText').should.equal('LR')
    }

    const leave = empty.find(ButtonHarness)
    await leave.read('label').should.equal('Leave Message')
    await leave.read('size').should.equal('sm')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
