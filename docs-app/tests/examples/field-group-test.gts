import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CheckboxHarness, FieldGroupHarness, LabelHarness, the } from '@ember-joinery/test-support'
import FieldGroupExample from 'docs-app/examples/field-group'
import { NotificationSet } from 'docs-app/tests/helpers/harnesses/examples/field-group'

module('Example | field-group', function (hooks) {
  setupRenderingTest(hooks)

  test('two sets of notification checkboxes, divided by a separator', async function () {
    await render(<template><FieldGroupExample /></template>)
    const group = new FieldGroupHarness({ index: 0 })
    const [responses, tasks] = NotificationSet.findAll()

    await group.read('separators').should.eql([''])
    await responses!.find(LabelHarness).read('text').should.equal('Responses')
    await the(
      responses!.description.startsWith('Get notified when ChatGPT responds'),
    ).should.be.true()
    const push = responses!.find(CheckboxHarness)
    await push.read('isChecked').should.be.true()
    await push.read('isDisabled').should.be.true()
    await push.read('label').should.equal('Push notifications')

    await tasks!.find(LabelHarness).read('text').should.equal('Tasks')
    await tasks!
      .read('description')
      .should.equal("Get notified when tasks you've created have updates. Manage tasks")
    // [&>a]:underline
    await tasks!.styleOf('descriptionLink', 'text-decoration-line').should.equal('underline')
    await the(tasks!.fields.map(field => field.label)).should.eql([
      'Push notifications',
      'Email notifications',
    ])
    const email = tasks!.findAll(CheckboxHarness)[1]!
    await email.check()
    await email.read('isChecked').should.be.true()
    // a checkbox group sits closer together
    await tasks!.find(FieldGroupHarness).styleOf('element', 'row-gap').should.equal('12px')
    await a11yAudit()
  })
})
