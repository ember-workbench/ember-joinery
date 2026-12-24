import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonGroupHarness, FieldHarness, InputHarness, the } from '@ember-joinery/test-support'
import InputButtonGroup from 'docs-app/examples/input-button-group'

module('Example | input-button-group', function (hooks) {
  setupRenderingTest(hooks)

  test('a labelled search input joined to its Search button', async function () {
    await render(<template><InputButtonGroup /></template>)
    const field = new FieldHarness()
    const group = field.find(ButtonGroupHarness)
    const input = group.find(InputHarness)
    const [search] = group.buttons
    // the FieldLabel names the input
    await input.read('label').should.equal('Search')
    await input.read('placeholder').should.equal('Type to search...')
    await search!.read('label').should.equal('Search')
    await search!.read('variant').should.equal('outline')

    // joined: the input’s end is square
    await input.styleOf('element', 'border-top-right-radius').should.equal('0px')
    // and the button’s start
    await search!.styleOf('element', 'border-top-left-radius').should.equal('0px')
    // side by side
    await the(Math.round((await input.boxOf()).right)).should.equal(
      Math.round((await search!.boxOf()).left),
    )

    await input.fillIn('avatars')
    await input.read('value').should.equal('avatars')
    await a11yAudit()
  })
})
