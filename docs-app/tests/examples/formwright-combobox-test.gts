import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { ComboboxFieldHarness } from '@ember-joinery/formwright/test-support'
import FormwrightCombobox from 'docs-app/examples/formwright-combobox'

class ProjectForm extends FormHarness {
  static override formName = 'project'
  @field(ComboboxFieldHarness) declare framework: ComboboxFieldHarness
}

module('Example | formwright-combobox', function (hooks) {
  setupRenderingTest(hooks)

  test('typing filters the frameworks, and choosing one fills the field', async function () {
    await render(<template><FormwrightCombobox /></template>)
    const project = new ProjectForm()
    await the(project.framework.label).should.equal('Framework')
    await project.framework.typeIn('n')
    await the(project.framework.items).should.eql(['Next.js', 'Nuxt.js'])
    await project.framework.select('Nuxt.js')
    await the(project.framework.value).should.equal('Nuxt.js')
    await the(project.framework.isDirty).should.be.true()
    await a11yAudit()
  })
})
