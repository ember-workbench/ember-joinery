import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CurrencyHarness, FormHarness, field } from '@ember-formwright/test-support'
import {
  NativeSelectFieldHarness,
  NumberFieldHarness,
} from '@ember-joinery/formwright/test-support'
import FormwrightNativeSelect from 'docs-app/examples/formwright-native-select'

class TaskForm extends FormHarness {
  static override formName = 'task'
  // `status` is the form's own (clean, dirty…), so the field's harness has another name.
  @field(NativeSelectFieldHarness, 'status') declare taskStatus: NativeSelectFieldHarness
  @field(NumberFieldHarness) declare estimate: NumberFieldHarness
  @field(CurrencyHarness) declare budget: CurrencyHarness
}

module('Example | formwright-native-select', function (hooks) {
  setupRenderingTest(hooks)

  test("a native select, a number and a currency, each in Joinery's controls", async function () {
    await render(<template><FormwrightNativeSelect /></template>)
    const task = new TaskForm()
    await the(task.taskStatus.value).should.equal('todo')
    await the(task.taskStatus.options).should.eql(['todo', 'in-progress', 'done', 'cancelled'])
    await task.taskStatus.select('done')
    await the(task.taskStatus.value).should.equal('done')

    await the(task.estimate.value).should.equal(3)
    await task.estimate.fillIn(5)
    await the(task.estimate.value).should.equal(5)

    await the(task.budget.value).should.equal('$1,200.00')
    await task.budget.fillIn('2500')
    await the(task.budget.value).should.equal('$2,500.00')
    await a11yAudit()
  })
})
