import { module, test } from 'qunit'
import { visit } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FormHarness, field } from '@ember-formwright/test-support'
import { CardHarness } from '@ember-joinery/test-support'
import {
  CheckboxFieldHarness,
  InputFieldHarness,
  SelectFieldHarness,
  SwitchFieldHarness,
  form,
} from '@ember-joinery/formwright/test-support'
import { PageHarness } from '../helpers/harnesses'

/** The project form, described once with Formwright's harness and Joinery's field harnesses. */
class ProjectForm extends FormHarness {
  static formName = 'project'
  @field(InputFieldHarness) name
  @field(SelectFieldHarness) plan
  @field(SwitchFieldHarness) notify
  @field(CheckboxFieldHarness) terms
}

/** The card around it, a Joinery harness that declares the form with `@form`. */
class ProjectCard extends CardHarness {
  static named = 'project'
  @form(ProjectForm) project
}

module('Acceptance | smoke', function (hooks) {
  setupApplicationTest(hooks)

  test("a Formwright form renders Joinery's inputs in shadcn's Field layout", async function () {
    await visit('/')
    const page = new PageHarness()
    await page.textOf('heading').should.equal('Joinery with Formwright')

    const project = new ProjectForm()
    await project.name.read('label').should.equal('Project name')
    await project.name.read('hint').should.equal('Shown on your dashboard.')
    // Joinery's Input
    await page.classesOf(project.name.control).should.include('jn-input')
    // Joinery's Select
    await project.plan.selectHarness.classesOf('trigger').should.include('jn-select-trigger')
    // Joinery's Switch
    await project.notify.switch.classesOf().should.include('jn-switch')
    // Joinery's Checkbox
    await project.terms.checkbox.classesOf().should.include('jn-checkbox')
    // each field is shadcn's Field
    await page.attributeOf(page.fieldIn(project.name.element), 'role').should.equal('group')
    // joinery.css takes Formwright's wrapper out of the Field's layout
    await page.styleOf(project.name.element, 'display').should.equal('contents')
    // joinery.css styles the Input
    await page.styleOf(project.name.control, 'height').should.equal('32px')
    await a11yAudit()
  })

  test("Formwright validates and saves what Joinery's controls write", async function () {
    await visit('/')
    const page = new PageHarness()
    const card = new ProjectCard()
    const { project } = card
    await card.read('title').should.equal('New project')

    await project.submit()
    await project.name.read('errors').should.eql(['Enter a project name.'])
    await project.plan.read('errors').should.eql(['Choose a plan.'])
    await project.terms.read('errors').should.eql(['Accept the terms to continue.'])
    await project.name.read('isInvalid').should.be.true()
    // the errors are shadcn's FieldError
    await page.attributeOf(page.errorIn(project.name.element), 'role').should.equal('alert')
    await a11yAudit()

    await project.name.fillIn('Atlas')
    await project.plan.select('pro')
    await project.terms.check()
    await project.notify.toggle()
    await project.plan.read('value').should.equal('pro')
    await project.plan.read('text').should.equal('Pro')
    await project.notify.read('value').should.be.false()
    await project.terms.read('value').should.be.true()
    // fixing a field clears its errors
    await project.name.read('isInvalid').should.be.false()

    await project.submit()
    await page.textOf('status').should.equal('Created Atlas.')
    await a11yAudit()
  })
})
