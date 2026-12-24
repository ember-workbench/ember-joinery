import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  FieldHarness,
  FieldSetHarness,
  LabelHarness,
  RadioGroupHarness,
  the,
} from '@ember-joinery/test-support'
import FieldChoiceCard from 'docs-app/examples/field-choice-card'

module('Example | field-choice-card', function (hooks) {
  setupRenderingTest(hooks)

  test('two cards, each a field inside its label; a press on a card chooses it', async function () {
    await render(<template><FieldChoiceCard /></template>)
    const set = new FieldSetHarness()
    const environment = new RadioGroupHarness()
    const [kubernetes, vm] = FieldHarness.findAll()
    const [kubernetesCard, vmCard] = LabelHarness.findAll()

    await set.read('legend').should.equal('Compute Environment')
    await set.read('description').should.equal('Select the compute environment for your cluster.')
    await environment.read('options').should.eql(['kubernetes', 'vm'])
    await environment.read('value').should.equal('kubernetes')
    // a card's title is its label
    await kubernetes!.read('label').should.equal('Kubernetes')
    await kubernetes!.read('description').should.equal('Run GPU workloads on a K8s cluster.')
    await vm!.read('title').should.equal('Virtual Machine')
    await environment.read('labelOf', 'vm').should.equal('Virtual Machine')

    const chosen = await kubernetesCard!.styleOf('element', 'background-color')
    const other = await vmCard!.styleOf('element', 'background-color')
    // the chosen card is tinted
    await the(chosen).should.not.equal(other)

    await vmCard!.click()
    await environment.read('value').should.equal('vm')
    await vmCard!.styleOf('element', 'background-color').should.equal(chosen)
    await a11yAudit()
  })
})
