import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { BadgeHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import BadgeSpinner from 'docs-app/examples/badge-spinner'

module('Example | badge-spinner', function (hooks) {
  setupRenderingTest(hooks)

  test('a spinner before one label and after the other', async function () {
    await render(<template><BadgeSpinner /></template>)
    const [deleting, generating] = BadgeHarness.findAll()
    await the([
      deleting!.text,
      deleting!.variant,
      generating!.text,
      generating!.variant,
    ]).should.eql(['Deleting', 'destructive', 'Generating', 'secondary'])
    for (const [badge, atTheStart] of [
      [deleting!, true],
      [generating!, false],
    ] as const) {
      const spinner = badge.find(SpinnerHarness)
      await spinner.read('label').should.equal('Loading')
      await spinner.read('role').should.equal('status')
      // the badge's size-3
      await spinner.styleOf('element', 'width').should.equal('12px')
      const box = await badge.boxOf()
      const left = (await spinner.boxOf()).left < box.left + box.width / 2
      // `${badge.text}: the spinner's side`
      await the(left).should.equal(atTheStart)
    }
    await a11yAudit()
  })
})
