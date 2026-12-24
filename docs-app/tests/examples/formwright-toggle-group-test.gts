import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { ToggleFieldHarness, ToggleGroupFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightToggleGroup from 'docs-app/examples/formwright-toggle-group'

class TextForm extends FormHarness {
  static override formName = 'text'
  @field(ToggleGroupFieldHarness) declare size: ToggleGroupFieldHarness
  @field(ToggleGroupFieldHarness) declare marks: ToggleGroupFieldHarness
  @field(ToggleFieldHarness) declare smallCaps: ToggleFieldHarness
}

module('Example | formwright-toggle-group', function (hooks) {
  setupRenderingTest(hooks)

  test('one size, any marks, and small caps on or off', async function () {
    await render(<template><FormwrightToggleGroup /></template>)
    const text = new TextForm()
    // the legend names the group
    await the(text.size.label).should.equal('Size')
    await the(text.size.value).should.eql(['md'])
    await text.size.toggle('lg')
    // one size at a time
    await the(text.size.value).should.eql(['lg'])

    await the(text.marks.value).should.eql(['bold'])
    // an icon item is named
    await text.marks.toggleGroup.read('label', 'italic').should.equal('Italic')
    await text.marks.select(['italic', 'underline'])
    await the(text.marks.value).should.eql(['italic', 'underline'])

    await the(text.smallCaps.value).should.be.false()
    await text.smallCaps.toggle()
    await the(text.smallCaps.value).should.be.true()
    await a11yAudit()
  })
})
