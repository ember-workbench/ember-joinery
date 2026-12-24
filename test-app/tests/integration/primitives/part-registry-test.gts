import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type Owner from '@ember/owner'
import type { WithBoundArgs } from '@glint/template'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { PartRegistry } from '@ember-joinery/primitives/part-registry'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

interface FxPartSignature {
  Args: { registry: PartRegistry<FxPart>; name: string }
}

/** A declaration: it renders nothing, and adds itself to its parent's registry. */
class FxPart extends Component<FxPartSignature> {
  constructor(owner: Owner, args: FxPartSignature['Args']) {
    super(owner, args)
    args.registry.add(this)
  }

  get name(): string {
    return this.args.name
  }

  override willDestroy(): void {
    super.willDestroy()
    this.args.registry.remove(this)
  }
}

interface FxListSignature {
  Blocks: { default: [{ Part: WithBoundArgs<typeof FxPart, 'registry'> }] }
}

/** A parent: it renders its block first, then reads the registry. */
class FxList extends Component<FxListSignature> {
  registry = new PartRegistry<FxPart>()

  get names(): string {
    return this.registry.items.map(item => item.name).join(', ')
  }

  <template>
    {{yield (hash Part=(component FxPart registry=this.registry))}}
    <p data-test-names>{{this.names}}</p>
  </template>
}

/** The names the list reads from its registry. */
const names = () => new FixtureHarness('names')

class State {
  @tracked showB = false
}

module('Integration | primitives | part-registry', function (hooks) {
  setupRenderingTest(hooks)

  test('the parts register in the first render', async function () {
    await render(
      <template>
        <FxList as |l|>
          <l.Part @name="a" />
          <l.Part @name="b" />
        </FxList>
      </template>,
    )
    await names().textOf().should.equal('a, b')
    await a11yAudit()
  })

  test('a part inside an if registers with no backtracking assertion', async function () {
    const state = new State()
    await render(
      <template>
        <FxList as |l|>
          <l.Part @name="a" />
          {{#if state.showB}}
            <l.Part @name="b" />
          {{/if}}
        </FxList>
      </template>,
    )
    await names().textOf().should.equal('a')

    state.showB = true
    await settled()
    // the part in the if registers
    await names().textOf().should.equal('a, b')

    state.showB = false
    await settled()
    // it goes when the if is false
    await names().textOf().should.equal('a')
    await a11yAudit()
  })

  test('items is a new list after each change, in the order of add', async function () {
    const registry = new PartRegistry<string>()
    const empty = registry.items
    registry.add('a')
    registry.add('b')
    const two = registry.items
    await the([...two]).should.eql(['a', 'b'])
    await the(two).should.not.equal(empty)
    registry.remove('a')
    await the([...registry.items]).should.eql(['b'])
    registry.remove('missing')
    // a remove of an unknown item does nothing
    await the([...registry.items]).should.eql(['b'])
  })
})
