import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AspectRatio } from '@ember-joinery/primitives/aspect-ratio'
import { AspectRatioHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const WIDESCREEN = 16 / 9
const PORTRAIT = 9 / 16

module('Integration | primitives | aspect-ratio', function (hooks) {
  setupRenderingTest(hooks)

  test('it holds its content to the ratio, as wide as its container', async function () {
    await render(
      <template>
        <div style="width: 320px">
          <AspectRatio @name="wide" @ratio={{WIDESCREEN}} class="mine">
            <div id="content" data-test-content style="width: 100%; height: 100%"></div>
          </AspectRatio>
        </div>
        <div style="width: 160px">
          <AspectRatio @name="tall" @ratio={{PORTRAIT}} />
        </div>
        <div style="width: 100px">
          <AspectRatio @name="square" />
        </div>
      </template>,
    )
    const wide = new AspectRatioHarness('wide')
    await wide.tagNameOf().should.equal('div')
    await wide.classesOf().should.include('mine')
    // no styles, so no slot
    await wide.attributeOf('element', 'data-slot').should.be.null()
    await wide.read('width').should.equal(320)
    // 320 × 9 / 16
    await wide.read('height').should.equal(180)
    await the(Math.round(wide.ratio * 1000) / 1000).should.equal(1.778)
    const content = new FixtureHarness('content')
    // the content fills it
    await the([
      await content.styleOf('element', 'width'),
      await content.styleOf('element', 'height'),
    ]).should.eql(['320px', '180px'])

    const tall = new AspectRatioHarness('tall')
    await the([tall.width, Math.round(tall.height * 100) / 100]).should.eql([160, 284.44])

    const square = new AspectRatioHarness('square')
    // a square without @ratio
    await the([square.width, square.height]).should.eql([100, 100])
    await a11yAudit()
  })

  test('it is the inner of two boxes, like Radix', async function () {
    await render(
      <template>
        <div style="width: 200px">
          <AspectRatio @ratio={{2}} style="color: rebeccapurple" />
        </div>
      </template>,
    )
    const harness = new AspectRatioHarness()
    const { wrapper, element } = harness
    await harness.attributeOf('wrapper', 'data-jn-aspect-ratio-wrapper').should.not.be.null()
    await the(wrapper.style.position).should.equal('relative')
    await the(wrapper.style.width).should.equal('100%')
    await the(wrapper.style.paddingBottom).should.equal('50%')
    await the(element.style.position).should.equal('absolute')
    await the([
      element.style.top,
      element.style.right,
      element.style.bottom,
      element.style.left,
    ]).should.eql(['0px', '0px', '0px', '0px'])
    // its own style stays
    await the(element.style.color).should.equal('rebeccapurple')
    await harness.read('height').should.equal(100)
    await a11yAudit()
  })

  test('it follows @ratio, and @as renders another tag', async function () {
    class State {
      @tracked ratio = 1
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 300px">
          <AspectRatio @as="section" aria-label="Map" @ratio={{state.ratio}} />
        </div>
      </template>,
    )
    const harness = new AspectRatioHarness()
    await harness.tagNameOf().should.equal('section')
    await harness.read('height').should.equal(300)
    state.ratio = 3
    await settled()
    await harness.read('height').should.equal(100)
    state.ratio = 0
    await settled()
    // a ratio it cannot use is a square
    await harness.read('height').should.equal(300)
    await a11yAudit()
  })
})
