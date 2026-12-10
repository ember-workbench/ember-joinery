import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import ComboboxInputGroup from 'docs-app/examples/combobox-input-group'
import { TimezoneCombobox } from 'docs-app/tests/helpers/harnesses/examples/combobox-input-group'

module('Example | combobox-input-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a globe addon before the input, and timezones in groups', async function () {
    await render(<template><ComboboxInputGroup /></template>)
    const combobox = new TimezoneCombobox()
    const addon = combobox.part('addon')
    await combobox.classesOf(addon).should.include('jn-input-group-addon')
    await combobox.classesOf(addon).should.include('jn-input-group-addon-align-inline-start')
    await combobox.attributeOf(addon, 'data-align').should.equal('inline-start')
    // the globe
    await combobox.locate('addonIcon').should.not.be.absent()
    const input = await combobox.boxOf('input')
    // the addon comes first
    await the((await combobox.boxOf(addon)).right <= input.left + 1).should.be.true()

    await combobox.locate(addon).click()
    // a press on the addon focuses the input
    await combobox.read('isFocused').should.be.true()

    await combobox.open()
    await combobox.read('groups').should.eql(['Americas', 'Europe', 'Asia/Pacific'])
    await combobox.read('items').should.have.length(18)
    await combobox.locate('separator').should.be.absent()
    // w-60, or the input group’s width and more
    await the((await combobox.read('contentWidth')) >= 240).should.be.true()
    await a11yAudit()

    await combobox.type('tokyo')
    await combobox.read('items').should.eql(['(GMT+9) Tokyo'])
    await combobox.pressKey('ArrowDown')
    await combobox.pressKey('Enter')
    await combobox.read('inputValue').should.equal('(GMT+9) Tokyo')
    await a11yAudit()
  })
})
