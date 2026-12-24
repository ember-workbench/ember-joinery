import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, DocumentHarness, the } from '@ember-joinery/test-support'
import AvatarBadge from 'docs-app/examples/avatar-badge'

/**
 * Upstream draws the initials and the count `--muted-foreground` on `--muted`, 4.34:1 in the
 * default theme, under the 4.5:1 WCAG AA asks of their 14px text (the Avatar page's
 * Accessibility notes say how an app can darken it). So the audit runs every rule but colour
 * contrast over the whole example, then colour contrast over all of it but those two.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]'], ['[data-slot="avatar-group-count"]']],
}

module('Example | avatar-badge', function (hooks) {
  setupRenderingTest(hooks)

  test('a green dot on the bottom right corner', async function () {
    await render(<template><AvatarBadge /></template>)
    const avatar = new AvatarHarness()
    await avatar.read('label').should.equal(avatar.isLoaded ? '@shadcn' : 'CN')
    // its colour is a class of your own
    await avatar.classesOf('badge').should.include('bg-green-600')
    const box = await avatar.boxOf()
    const dot = await avatar.boxOf('badge')
    await the(dot.right).should.equal(box.right)
    await the(dot.bottom).should.equal(box.bottom)
    // size-2.5
    await avatar.styleOf('badge', 'width').should.equal('10px')
    const page = await new DocumentHarness().styleOf('body', 'background-color')
    await avatar.styleOf('badge', 'background-color').should.not.equal(page)
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
