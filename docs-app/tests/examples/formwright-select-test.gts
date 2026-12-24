import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { FieldHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { SelectFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightSelect from 'docs-app/examples/formwright-select'

class LanguageForm extends FormHarness {
  static override formName = 'language-preferences'
  @field(SelectFieldHarness) declare language: SelectFieldHarness
}

module('Example | formwright-select', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('a language must be chosen, and not Auto', async function () {
    await render(
      <template>
        <FormwrightSelect />
        <Toaster />
      </template>,
    )
    const preferences = new LanguageForm()
    // the Joinery Field that lays the field out
    const field = new FieldHarness({ within: preferences.language.element })
    await field.attributeOf('element', 'data-orientation').should.equal('responsive')
    await the(preferences.language.text).should.equal('Select')

    await preferences.submit()
    await the(preferences.language.errors).should.eql(['Please select your spoken language.'])
    await a11yAudit()

    await preferences.language.open()
    await the(preferences.language.options).should.eql([
      'auto',
      'en',
      'es',
      'fr',
      'de',
      'it',
      'zh',
      'ja',
    ])
    await preferences.language.selectHarness.pressOption('auto')
    await the(preferences.language.errors).should.eql([
      'Auto-detection is not allowed. Please select a specific language.',
    ])

    await preferences.language.select('fr')
    await the(preferences.language.text).should.equal('French')
    await preferences.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      language: 'fr',
    })
    await a11yAudit()
  })
})
