import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { FieldHarness, ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import { InputFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightTextarea from 'docs-app/examples/formwright-textarea'

class PersonalizationForm extends FormHarness {
  static override formName = 'personalization'
  @field(InputFieldHarness) declare about: InputFieldHarness
}

module('Example | formwright-textarea', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('"More about you" needs ten characters', async function () {
    await render(
      <template>
        <FormwrightTextarea />
        <Toaster />
      </template>,
    )
    const personalization = new PersonalizationForm()
    // the Joinery Field that lays the field out
    const field = new FieldHarness({ within: personalization.about.element })
    await field.tagNameOf(personalization.about.control).should.equal('textarea')
    await field.classesOf(personalization.about.control).should.include('jn-textarea')
    await the(personalization.about.hint).should.equal(
      'Tell us more about yourself. This will be used to help us personalize your experience.',
    )
    await personalization.submit()
    await the(personalization.about.errors).should.eql(['Please provide at least 10 characters.'])
    await a11yAudit()

    await personalization.about.fillIn("I'm a software engineer.")
    await personalization.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      about: "I'm a software engineer.",
    })
    await a11yAudit()
  })
})
