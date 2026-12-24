import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AspectRatio } from '@ember-joinery/ember'
import { AspectRatioHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

const WIDESCREEN = 16 / 9
const PORTRAIT = 9 / 16

module('Integration | components | aspect-ratio', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders the primitive with upstream data attributes', async function () {
    await render(
      <template>
        <div style="width: 384px">
          <AspectRatio @name="photo" @ratio={{WIDESCREEN}} class="mine">
            <div id="fill" data-test-fill style="width: 100%; height: 100%"></div>
          </AspectRatio>
        </div>
      </template>,
    )
    const photo = new AspectRatioHarness('photo')
    await photo.tagNameOf().should.equal('div')
    await photo.classesOf().should.include('jn-aspect-ratio')
    await photo.classesOf().should.include('mine')
    await photo.attributeOf('element', 'data-slot').should.equal('aspect-ratio')
    await photo.attributeOf('element', 'data-test-jn').should.equal('aspect-ratio')
    await photo.attributeOf('wrapper', 'data-jn-aspect-ratio-wrapper').should.not.be.null()
    // 384 × 9 / 16
    await the([photo.width, photo.height]).should.eql([384, 216])
    const fill = fixture('fill')
    // its content fills it
    await the([
      await fill.styleOf('element', 'width'),
      await fill.styleOf('element', 'height'),
    ]).should.eql(['384px', '216px'])
    await a11yAudit()
  })

  test('square and portrait, and an image inside that fills it', async function () {
    await render(
      <template>
        <div style="width: 192px">
          <AspectRatio @name="square" @ratio={{1}} />
        </div>
        <div style="width: 160px">
          <AspectRatio @name="portrait" @ratio={{PORTRAIT}}>
            <img
              data-test-image
              alt="A placeholder"
              src="data:image/gif;base64,R0lGODlhAQABAAAAACw="
              style="position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover"
            />
          </AspectRatio>
        </div>
      </template>,
    )
    const square = new AspectRatioHarness('square')
    await the([square.width, square.height]).should.eql([192, 192])
    await square.read('ratio').should.equal(1)
    const portrait = new AspectRatioHarness('portrait')
    // 160 × 16 / 9
    await the(Math.round(portrait.height * 100) / 100).should.equal(284.44)
    const image = fixture('image')
    const height = Number.parseFloat(await image.styleOf('element', 'height'))
    // the image fills it
    await the(Math.round(height * 100) / 100).should.equal(284.44)
    await image.styleOf('element', 'width').should.equal('160px')
    await a11yAudit()
  })

  test('RTL: it lays out the same, and fills its container from the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 320px">
            <AspectRatio @name="rtl" @ratio={{WIDESCREEN}} />
          </div>
        </DirectionProvider>
      </template>,
    )
    const rtl = new AspectRatioHarness('rtl')
    await the([rtl.width, rtl.height]).should.eql([320, 180])
    const { left } = await rtl.boxOf('wrapper')
    // the inner box covers the outer one
    await the((await rtl.boxOf()).left).should.equal(left)
    await a11yAudit()
  })
})
