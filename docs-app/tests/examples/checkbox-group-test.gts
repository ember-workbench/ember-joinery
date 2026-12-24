import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldSetHarness, the } from '@ember-joinery/test-support'
import CheckboxGroup from 'docs-app/examples/checkbox-group'

module('Example | checkbox-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a list of checkboxes under a legend, two checked', async function () {
    await render(<template><CheckboxGroup /></template>)
    const set = new FieldSetHarness()
    const boxes = set.findAll(CheckboxHarness)

    await set.read('legend').should.equal('Show these items on the desktop:')
    await set.read('legendVariant').should.equal('label')
    await set.read('description').should.equal('Select the items you want to show on the desktop.')
    await the(boxes.map(box => box.label)).should.eql([
      'Hard disks',
      'External disks',
      'CDs, DVDs, and iPods',
      'Connected servers',
    ])
    await the(boxes.map(box => box.isChecked)).should.eql([true, true, false, false])
    await boxes[3]!.check()
    await boxes[3]!.read('isChecked').should.be.true()
    await a11yAudit()
  })
})
