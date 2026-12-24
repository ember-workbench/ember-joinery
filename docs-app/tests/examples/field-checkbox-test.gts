import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  CheckboxHarness,
  FieldGroupHarness,
  FieldHarness,
  FieldSetHarness,
  LabelHarness,
  the,
} from '@ember-joinery/test-support'
import FieldCheckbox from 'docs-app/examples/field-checkbox'

module('Example | field-checkbox', function (hooks) {
  setupRenderingTest(hooks)

  test('a set of desktop items, a separator, then a described checkbox', async function () {
    await render(<template><FieldCheckbox /></template>)
    const group = new FieldGroupHarness()
    const items = new FieldSetHarness()

    await items.read('legend').should.equal('Show these items on the desktop')
    await items.read('legendVariant').should.equal('label')
    await items
      .read('description')
      .should.equal('Select the items you want to show on the desktop.')
    await the(items.fields.map(field => field.label)).should.eql([
      'Hard disks',
      'External disks',
      'CDs, DVDs, and iPods',
      'Connected servers',
    ])
    await the(items.findAll(CheckboxHarness).map(box => box.isChecked)).should.eql([
      false,
      false,
      false,
      false,
    ])
    await group.read('separators').should.eql([''])

    const sync = group.fields.at(-1)!
    await sync.read('label').should.equal('Sync Desktop & Documents folders')
    await sync
      .read('description')
      .should.equal(
        'Your Desktop & Documents folders are being synced with iCloud Drive. You can access them from other devices.',
      )
    await sync.find(CheckboxHarness).read('isChecked').should.be.true()
    // beside a description, the checkbox sits at the top
    await the(flexAlignment(await sync.styleOf('element', 'align-items'))).should.equal(
      'flex-start',
    )
    await a11yAudit()
  })

  test('a press on a label checks its box', async function () {
    await render(<template><FieldCheckbox /></template>)
    const disks = new FieldHarness({ index: 0 })
    const label = disks.find(LabelHarness)
    await label.click()
    await disks.find(CheckboxHarness).read('isChecked').should.be.true()
    // font-normal
    await label.styleOf('element', 'font-weight').should.equal('400')
    await a11yAudit()
  })
})
