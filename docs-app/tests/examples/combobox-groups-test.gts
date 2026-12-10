import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import ComboboxGroups from 'docs-app/examples/combobox-groups'
import { Combobox } from 'docs-app/tests/helpers/harnesses/examples/combobox-groups'

module('Example | combobox-groups', function (hooks) {
  setupRenderingTest(hooks)

  test('timezones in three groups, filtered group by group', async function () {
    await render(<template><ComboboxGroups /></template>)
    const combobox = new Combobox()
    await combobox.open()
    await combobox.read('groups').should.eql(['Americas', 'Europe', 'Asia/Pacific'])
    await combobox.read('items').should.have.length(18)
    await combobox.read('separators').should.have.length(2)
    await a11yAudit()

    await combobox.type('gmt+1)')
    await combobox.read('groups').should.eql(['Europe', 'Asia/Pacific'])
    await combobox
      .read('items')
      .should.eql([
        '(GMT+1) Paris',
        '(GMT+1) Berlin',
        '(GMT+1) Rome',
        '(GMT+1) Madrid',
        '(GMT+1) Amsterdam',
        '(GMT+11) Sydney',
      ])
    await combobox.pressKey('ArrowUp')
    // ArrowUp goes round to the last
    await combobox.read('highlighted').should.equal('(GMT+11) Sydney')
    await combobox.pressKey('Enter')
    await combobox.read('inputValue').should.equal('(GMT+11) Sydney')
    await a11yAudit()
  })
})
