import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import Component from '@glimmer/component'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { FieldsHarness } from 'test-app/tests/helpers/harnesses/primitives/id'
import { idFor } from '@ember-joinery/primitives/id'

/** A field that names its parts from its own id, as Joinery's components do. */
class Field extends Component<{ Args: { label: string; hint: string } }> {
  get inputId() {
    return idFor(this, 'input')
  }

  <template>
    {{! idFor works as a helper too }}
    <label for={{this.inputId}}>{{@label}}</label>
    <input id={{this.inputId}} type="email" aria-describedby={{idFor this "hint"}} />
    <p id={{idFor this "hint"}}>{{@hint}}</p>
  </template>
}

module('Integration | primitives | id', function (hooks) {
  setupRenderingTest(hooks)

  test('idFor is stable for an object, and derives part ids from it', async function () {
    const dialog = {}
    const other = {}
    const root = idFor(dialog)
    // a jn- id
    await the(root).should.match(/^jn-\d+$/)
    // the same object always gets the same id
    await the(idFor(dialog)).should.equal(root)
    // another object gets another
    await the(idFor(other)).should.not.equal(root)
    await the(idFor(dialog, 'content')).should.equal(`${root}-content`)
    await the(idFor(dialog, 'title')).should.equal(`${root}-title`)
    await a11yAudit()
  })

  test('in a template, it ties a component’s parts together', async function () {
    await render(
      <template>
        <Field @label="Email" @hint="We never share it." />
        <Field @label="Backup email" @hint="For account recovery." />
      </template>,
    )
    const fields = new FieldsHarness()
    const [input, second] = fields.inputs
    await the(input!.id.endsWith('-input')).should.be.true()
    await fields.attributeOf('label', 'for').should.equal(input!.id)
    await fields.textOf('hint').should.equal('We never share it.')
    // each instance has its own
    await the(second!.id).should.not.equal(input!.id)
    await a11yAudit()
  })
})
