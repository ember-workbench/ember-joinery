import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { Stage } from 'test-app/tests/helpers/harnesses/primitives/as'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | as', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders @tag, with the attributes, modifiers and block given', async function () {
    let clicks = 0
    const count = () => (clicks += 1)
    await render(
      <template>
        <As @tag="button" type="button" class="go" data-test-go {{on "click" count}}>Go</As>
      </template>,
    )
    const go = fixture('go')
    await go.tagNameOf('element').should.equal('button')
    await go.classesOf('element').should.include('go')
    await go.attributeOf('element', 'type').should.equal('button')
    await go.textOf('element').should.equal('Go')
    await go.locate().click()
    // modifiers reach the element
    await the(clicks).should.equal(1)
    await a11yAudit()
  })

  test('@as renders another tag in place of @tag', async function () {
    await render(
      <template>
        <div data-test-stage>
          <As @as="a" @tag="button" title="Details" data-test-details>Details</As>
          <As @tag="a" href="#more" data-test-more>More</As>
          <As @as="h2" @tag="div" data-test-heading>Heading</As>
          <As id="plain" data-test-plain>Plain</As>
        </div>
      </template>,
    )
    // @as wins over @tag
    await fixture('details').tagNameOf('element').should.equal('a')
    await fixture('details').attributeOf('element', 'title').should.not.be.null()
    await fixture('details').textOf('element').should.equal('Details')
    await new Stage('stage').locate('button').should.be.absent()
    await fixture('more').tagNameOf('element').should.equal('a')
    await fixture('more').attributeOf('element', 'href').should.not.be.null()
    await fixture('more').textOf('element').should.equal('More')
    await fixture('heading').tagNameOf('element').should.equal('h2')
    await fixture('heading').textOf('element').should.equal('Heading')
    // a div without either
    await fixture('plain').tagNameOf('element').should.equal('div')
    await fixture('plain').textOf('element').should.equal('Plain')
    await a11yAudit()
  })

  test('changing @as swaps the element, keeping the block', async function () {
    class State {
      @tracked tag: TagName = 'span'
    }
    const state = new State()
    await render(
      <template>
        <As @as={{state.tag}} id="swap" data-test-swap>Content</As>
      </template>,
    )
    await fixture('swap').tagNameOf('element').should.equal('span')

    state.tag = 'strong'
    await settled()
    await fixture('swap').tagNameOf('element').should.equal('strong')
    await fixture('swap').textOf('element').should.equal('Content')
    await a11yAudit()
  })
})
