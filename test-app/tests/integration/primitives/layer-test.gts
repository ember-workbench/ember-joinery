import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { isInTopLayer as primitiveIsInTopLayer, topLayer } from '@ember-joinery/primitives/layer'
import { dismissableLayers } from '@ember-joinery/primitives/dismiss'
import { isInTopLayer, pressEscape, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  FxLayeredPopover,
  FxLayeredPopoverHarness,
} from 'test-app/tests/fixtures/primitives/layered-popover'

class State {
  @tracked shown = true
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

/** Elements the browser centres in the viewport, as it does popovers, so they overlap. */
const Overlapping = <template>
  <style>
    .layer-test {
      width: 120px;
      height: 80px;
    }
  </style>
</template>

module('Integration | primitives | layer', function (hooks) {
  setupRenderingTest(hooks)

  test('it puts the element in the top layer, and takes it out again', async function () {
    const state = new State()
    await render(
      <template>
        <div style="overflow: hidden; width: 0; height: 0">
          {{#if state.shown}}
            <div data-test-layer popover="hint" {{topLayer}}>Above everything</div>
          {{/if}}
        </div>
      </template>,
    )
    const layer = fixture('layer').element
    // shown once the render is over
    await the(isInTopLayer(layer)).should.be.true()
    await the(primitiveIsInTopLayer(layer)).should.be.true()
    await fixture('layer').attributeOf('element', 'popover').should.equal('manual')
    // its container does not clip it
    await the((await fixture('layer').boxOf()).width).should.be.above(0)
    await a11yAudit()

    state.shown = false
    await settled()
    await the(isInTopLayer(layer)).should.be.false()
  })

  test('a layer inside another goes above it, even when they open together', async function () {
    await render(
      <template>
        <Overlapping />
        <div data-test-outer class="layer-test" {{topLayer}}>
          Outer
          <div data-test-inner class="layer-test" {{topLayer}}>Inner</div>
        </div>
      </template>,
    )
    const inner = fixture('inner').element
    await the(isInTopLayer(fixture('outer').element)).should.be.true()
    await the(isInTopLayer(inner)).should.be.true()
    const rect = await fixture('inner').boxOf()
    const top = document.elementFromPoint(rect.left + rect.width / 2, rect.top + rect.height / 2)
    // the inner layer is on top where they overlap
    await the(inner.contains(top)).should.be.true()
    await a11yAudit()
  })

  test('the modifier puts the popover attribute back', async function () {
    const state = new State()
    await render(
      <template>
        <div data-test-layer popover="hint" {{(if state.shown (modifier topLayer popover="auto"))}}>
          Hi
        </div>
      </template>,
    )
    const layer = fixture('layer')
    await layer.attributeOf('element', 'popover').should.equal('auto')
    await the(isInTopLayer(layer.element)).should.be.true()
    await a11yAudit()

    state.shown = false
    await settled()
    // out of the top layer
    await the(isInTopLayer(layer.element)).should.be.false()
    // the element’s own value is back
    await layer.attributeOf('element', 'popover').should.equal('hint')
  })

  test('an auto popover tells its component when the browser hides it', async function () {
    await render(
      <template>
        <FxLayeredPopover @name="first" @popover="auto" as |p|>
          <p.Trigger>First</p.Trigger>
          <p.Content>First content</p.Content>
        </FxLayeredPopover>
        <FxLayeredPopover @name="second" @popover="auto" as |p|>
          <p.Trigger>Second</p.Trigger>
          <p.Content>Second content</p.Content>
        </FxLayeredPopover>
      </template>,
    )
    const first = new FxLayeredPopoverHarness('first')
    const second = new FxLayeredPopoverHarness('second')
    await first.open()
    await first.read('isInTopLayer').should.be.true()
    await first.attributeOf('content', 'popover').should.equal('auto')

    // Opening another auto popover hides the first, as the browser's light dismiss does.
    await second.open()
    await settled()
    // the first closed with the browser
    await first.read('isOpen').should.be.false()
    await second.read('isInTopLayer').should.be.true()

    second.content!.hidePopover()
    await settled()
    // and when something else hides it
    await second.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('Escape leaves an auto popover on top to the browser', async function () {
    await render(
      <template>
        <FxLayeredPopover @name="manual" as |outer|>
          <outer.Trigger>Manual</outer.Trigger>
          <outer.Content>
            <FxLayeredPopover @name="auto" @popover="auto" as |inner|>
              <inner.Trigger>Auto</inner.Trigger>
              <inner.Content>Auto content</inner.Content>
            </FxLayeredPopover>
          </outer.Content>
        </FxLayeredPopover>
      </template>,
    )
    const manual = new FxLayeredPopoverHarness('manual')
    const auto = new FxLayeredPopoverHarness('auto')
    await manual.open()
    await auto.open()
    // the nested auto popover keeps its parent open
    await auto.read('isInTopLayer').should.be.true()
    // and is on top of the stack
    await the<Element | null | undefined>(dismissableLayers().at(-1)).should.equal(auto.content)

    let prevented: boolean | undefined
    const listen = (event: KeyboardEvent) => (prevented = event.defaultPrevented)
    document.addEventListener('keydown', listen)
    await pressEscape(auto.trigger)
    document.removeEventListener('keydown', listen)
    // the manual layer underneath stays
    await manual.read('isOpen').should.be.true()
    // the keydown goes on to the browser, whose close request it is
    await the(prevented).should.be.false()
    await a11yAudit()
  })
})
