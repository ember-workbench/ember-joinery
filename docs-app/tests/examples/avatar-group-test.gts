import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarGroupHarness } from '@ember-joinery/test-support'
import AvatarGroup from 'docs-app/examples/avatar-group'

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

module('Example | avatar-group', function (hooks) {
  setupRenderingTest(hooks)

  test('three avatars, overlapping, in grey', async function () {
    await render(<template><AvatarGroup /></template>)
    const group = new AvatarGroupHarness()
    await group.classesOf().should.include('grayscale')
    const [shadcn, maxleiter, evilrabbit] = group.avatars
    await group.read('avatars').should.have.length(3)
    await shadcn!.read('label').should.equal(shadcn!.isLoaded ? '@shadcn' : 'CN')
    await maxleiter!.read('label').should.equal(maxleiter!.isLoaded ? '@maxleiter' : 'LR')
    await evilrabbit!.read('label').should.equal(evilrabbit!.isLoaded ? '@evilrabbit' : 'ER')
    // -space-x-2
    await shadcn!.styleOf('element', 'margin-inline-end').should.equal('-8px')
    // no count
    await group.read('count').should.be.null()
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
