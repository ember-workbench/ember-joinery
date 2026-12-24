import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarGroupHarness, IconHarness } from '@ember-joinery/test-support'
import AvatarGroupCountIcon from 'docs-app/examples/avatar-group-count-icon'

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

module('Example | avatar-group-count-icon', function (hooks) {
  setupRenderingTest(hooks)

  test('three avatars, and a plus where the count goes', async function () {
    await render(<template><AvatarGroupCountIcon /></template>)
    const group = new AvatarGroupHarness()
    await group.read('avatars').should.have.length(3)
    // an icon, no text
    await group.read('count').should.equal('')
    const icon = group.find(IconHarness)
    await icon.read('isDecorative').should.be.true()
    // size-4 in the count
    await icon.styleOf('element', 'width').should.equal('16px')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
