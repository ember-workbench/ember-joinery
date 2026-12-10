import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, the } from '@ember-joinery/test-support'
import CheckboxIndeterminate from 'docs-app/examples/checkbox-indeterminate'
import { SelectAll } from 'docs-app/tests/helpers/harnesses/examples/checkbox-indeterminate'

const ITEMS = ['hard-disks', 'external-disks', 'cds-dvds', 'connected-servers']

module('Example | checkbox-indeterminate', function (hooks) {
  setupRenderingTest(hooks)

  test('"select all" is indeterminate while only some items are checked', async function () {
    await render(<template><CheckboxIndeterminate /></template>)
    const all = new SelectAll('all')
    const items = ITEMS.map(id => new CheckboxHarness(id))
    const checked = () => items.map(item => item.isChecked)

    await all.read('label').should.equal('Show these items on the desktop')
    await all.read('isIndeterminate').should.be.true()
    await the(checked()).should.eql([true, true, false, false])
    // a minus
    await all.attributeOf('indicatorPath', 'd').should.equal('M5 12h14')

    await all.click()
    // a click on it checks everything
    await all.read('isChecked').should.be.true()
    await the(checked()).should.eql([true, true, true, true])

    await all.click()
    await all.read('state').should.equal('unchecked')
    await the(checked()).should.eql([false, false, false, false])

    await items[2]!.check()
    // one checked item makes it indeterminate again
    await all.read('isIndeterminate').should.be.true()
    await items[2]!.read('label').should.equal('CDs, DVDs, and iPods')
    for (const item of [items[0]!, items[1]!, items[3]!]) await item.check()
    // and every item checks it
    await all.read('isChecked').should.be.true()
    await a11yAudit()
  })
})
