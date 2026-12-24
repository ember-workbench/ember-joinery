import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, TableHarness, the } from '@ember-joinery/test-support'
import CheckboxTable from 'docs-app/examples/checkbox-table'

module('Example | checkbox-table', function (hooks) {
  setupRenderingTest(hooks)

  test('a checkbox on each row, and one in the header that checks them all', async function () {
    await render(<template><CheckboxTable /></template>)
    const people = new TableHarness()
    const all = new CheckboxHarness('select-all')
    const rows = ['1', '2', '3', '4'].map(id => new CheckboxHarness(`row-${id}`))
    const checked = () => rows.map(row => row.isChecked)
    const selected = () => people.rowElements.map(row => row.dataset['state'] === 'selected')

    await people.read('columns').should.eql(['', 'Name', 'Email', 'Role'])
    await the(people.rows[1]).should.eql([
      '',
      'Marcus Rodriguez',
      'marcus.rodriguez@example.com',
      'User',
    ])
    await all.read('label').should.equal('Select all rows')
    await rows[0]!.read('label').should.equal('Select Sarah Chen')
    // Sarah Chen starts selected
    await the(checked()).should.eql([true, false, false, false])
    // and her row says so
    await the(selected()).should.eql([true, false, false, false])
    await all.read('isChecked').should.be.false()
    // a selected row is shaded (data-[state=selected]:bg-muted)
    await the(await people.styleOf(people.row(0), 'background-color')).should.not.equal(
      await people.styleOf(people.row(1), 'background-color'),
    )

    await all.check()
    // the header checks every row
    await the(checked()).should.eql([true, true, true, true])
    await the(selected()).should.eql([true, true, true, true])

    await rows[2]!.uncheck()
    // one unchecked row unchecks the header
    await all.read('isChecked').should.be.false()
    await the(checked()).should.eql([true, true, false, true])

    await rows[2]!.check()
    // and checking it again checks the header
    await all.read('isChecked').should.be.true()

    await all.uncheck()
    // the header unchecks every row
    await the(checked()).should.eql([false, false, false, false])
    await the(selected()).should.eql([false, false, false, false])
    await a11yAudit()
  })
})
