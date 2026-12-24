import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { MaskedInputHarness } from '@ember-joinery/maskito/test-support'
import MaskedInputPresets from 'docs-app/examples/masked-input-presets'

module('Example | masked-input-presets', function (hooks) {
  setupRenderingTest(hooks)

  test('a price, a date and a time, each read back as a value', async function () {
    await render(<template><MaskedInputPresets /></template>)
    const price = new MaskedInputHarness('price')
    const birthday = new MaskedInputHarness('birthday')
    const start = new MaskedInputHarness('start')

    await price.typeText('1234.567')
    // a prefix, thousands, and two decimals at most
    await price.read('value').should.equal('$1,234.56')
    await price.read('description').should.equal('Reads as 1234.56')

    await birthday.typeText('07041990')
    await birthday.read('value').should.equal('07/04/1990')
    await birthday.read('description').should.equal('Reads as Wed Jul 04 1990')

    await start.typeText('0930p')
    // a 12-hour clock
    await the(start.value.replace(/\u00a0/g, ' ')).should.equal('09:30 PM')
    await start.read('description').should.equal('Reads as 1290 minutes after midnight')
    await a11yAudit()
  })
})
