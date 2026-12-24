import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { LabelHarness } from '@ember-joinery/test-support'
import LabelNative from 'docs-app/examples/label-native'

/** A label of a checkbox, and whether that checkbox is checked. */
class CheckboxLabel extends LabelHarness {
  get isControlChecked(): boolean {
    return (this.control as HTMLInputElement).checked
  }
}

module('Example | label-native', function (hooks) {
  setupRenderingTest(hooks)

  test('each label names its checkbox, and dims beside a disabled one', async function () {
    await render(<template><LabelNative /></template>)
    const [terms, marketing] = CheckboxLabel.findAll()
    await terms!.read('text').should.equal('Accept terms and conditions')
    await terms!.attributeOf('control', 'type').should.equal('checkbox')

    await terms!.click()
    // a click on the label toggles its checkbox
    await terms!.read('isControlChecked').should.be.true()
    await terms!.click()
    await terms!.read('isControlChecked').should.be.false()
    await terms!.styleOf('element', 'opacity').should.equal('1')

    await marketing!.read('text').should.equal('Send me marketing emails')
    await marketing!.read('isControlDisabled').should.be.true()
    // peer-disabled:opacity-50
    await marketing!.styleOf('element', 'opacity').should.equal('0.5')
    await marketing!.click()
    // a disabled checkbox stays as it is
    await marketing!.read('isControlChecked').should.be.false()
    await a11yAudit()
  })
})
