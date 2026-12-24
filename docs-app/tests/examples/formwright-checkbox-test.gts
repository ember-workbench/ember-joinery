import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { Toaster } from '@ember-joinery/ember'
import { ToasterHarness, setupToaster, the } from '@ember-joinery/test-support'
import {
  CheckboxFieldHarness,
  CheckboxGroupFieldHarness,
} from '@ember-joinery/formwright/test-support'
import FormwrightCheckbox from 'docs-app/examples/formwright-checkbox'

class NotificationsForm extends FormHarness {
  static override formName = 'notifications'
  @field(CheckboxFieldHarness) declare responses: CheckboxFieldHarness
  @field(CheckboxGroupFieldHarness) declare tasks: CheckboxGroupFieldHarness
}

module('Example | formwright-checkbox', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('Responses is checked and fixed; Tasks needs one', async function () {
    await render(
      <template>
        <FormwrightCheckbox />
        <Toaster />
      </template>,
    )
    const notifications = new NotificationsForm()
    await the(notifications.responses.value).should.be.true()
    await the(notifications.responses.isDisabled).should.be.true()
    await the(notifications.tasks.label).should.equal('Tasks')
    await the(notifications.tasks.options).should.eql(['push', 'email'])

    await notifications.submit()
    await the(notifications.tasks.errors).should.eql([
      'Please select at least one notification type.',
    ])
    await a11yAudit()

    await notifications.tasks.toggle('email')
    await the(notifications.tasks.value).should.eql(['email'])
    await notifications.submit()
    await the(JSON.parse(new ToasterHarness().toast().description!)).should.eql({
      responses: true,
      tasks: ['email'],
    })
    await a11yAudit()
  })
})
