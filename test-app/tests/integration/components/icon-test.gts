import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Album, ArrowUp, BadgeAlert, ChartScatter, CirclePlay, Database } from 'lucide'
import { Icon, type IconNode } from '@ember-joinery/ember'
import { IconHarness, the } from '@ember-joinery/test-support'
import { DrawnIcon } from 'test-app/tests/helpers/harnesses/components/icon'

const tags = (svg: Element) => [...svg.children].map(child => child.tagName)

module('Integration | components | icon', function (hooks) {
  setupRenderingTest(hooks)

  test('it draws a lucide icon as lucide does, decorative by default', async function () {
    await render(<template><Icon @icon={{ArrowUp}} class="mine" /></template>)
    const icon = new IconHarness()
    const svg = icon.element
    await the(svg.namespaceURI).should.equal('http://www.w3.org/2000/svg')
    await icon.attributeOf('element', 'width').should.equal('24')
    await icon.attributeOf('element', 'height').should.equal('24')
    await icon.attributeOf('element', 'viewBox').should.equal('0 0 24 24')
    await icon.attributeOf('element', 'fill').should.equal('none')
    await icon.attributeOf('element', 'stroke').should.equal('currentColor')
    await icon.attributeOf('element', 'stroke-width').should.equal('2')
    await icon.attributeOf('element', 'stroke-linecap').should.equal('round')
    await icon.attributeOf('element', 'stroke-linejoin').should.equal('round')
    await icon.classesOf().should.include('lucide')
    await icon.classesOf().should.include('mine')
    await the(tags(svg)).should.eql(['path', 'path'])
    await icon.attributeOf(svg.children[0]!, 'd').should.equal('m5 12 7-7 7 7')
    await the(svg.children[0]!.namespaceURI).should.equal('http://www.w3.org/2000/svg')
    // hidden from assistive technology
    await icon.read('isDecorative').should.be.true()
    await icon.read('label').should.be.null()
    await a11yAudit()
  })

  test('it draws every element lucide uses, with its attributes', async function () {
    await render(
      <template>
        <Icon @icon={{Database}} @name="ellipse" />
        <Icon @icon={{Album}} @name="rect" />
        <Icon @icon={{BadgeAlert}} @name="line" />
        <Icon @icon={{CirclePlay}} @name="polygon" />
        <Icon @icon={{ChartScatter}} @name="circle" />
      </template>,
    )
    const icon = (name: string) => new DrawnIcon(name)
    const svg = (name: string) => icon(name).element
    await the(tags(svg('ellipse'))).should.eql(['ellipse', 'path', 'path'])
    const ellipse = svg('ellipse').children[0]!
    await icon('ellipse').attributeOf(ellipse, 'rx').should.equal('9')
    await icon('ellipse').attributeOf(ellipse, 'ry').should.equal('3')
    await the(tags(svg('rect'))).should.eql(['rect', 'polyline'])
    const rect = svg('rect').children[0]!
    await icon('rect').attributeOf(rect, 'rx').should.equal('2')
    await icon('rect').attributeOf(rect, 'width').should.equal('18')
    await icon('rect').attributeOf(svg('rect').children[1]!, 'points').should.not.be.null()
    await the(tags(svg('line'))).should.include('line')
    const line = icon('line').line
    await icon('line').attributeOf(line, 'x1').should.not.be.null()
    await icon('line').attributeOf(line, 'y2').should.not.be.null()
    await the(tags(svg('polygon'))).should.include('polygon')
    const dot = icon('circle').circle
    await icon('circle').attributeOf(dot, 'r').should.not.be.null()
    await icon('circle').attributeOf(dot, 'fill').should.equal('currentColor')
    for (const element of icon('circle').drawn) {
      // no React key on the element
      await the(element.hasAttribute('key')).should.be.false()
    }
    await a11yAudit()
  })

  test('@size, @color, @strokeWidth and @absoluteStrokeWidth, as lucide-react props', async function () {
    await render(
      <template>
        <Icon @icon={{ArrowUp}} @name="sized" @size={{16}} @color="red" @strokeWidth={{1.5}} />
        <Icon @icon={{ArrowUp}} @name="absolute" @size={{48}} @absoluteStrokeWidth={{true}} />
      </template>,
    )
    const sized = new IconHarness('sized')
    await sized.attributeOf('element', 'width').should.equal('16')
    await sized.attributeOf('element', 'height').should.equal('16')
    await sized.attributeOf('element', 'stroke').should.equal('red')
    await sized.attributeOf('element', 'stroke-width').should.equal('1.5')
    await new IconHarness('absolute').attributeOf('element', 'stroke-width').should.equal('1')
    await a11yAudit()
  })

  test('@label makes a standalone icon an image with a name', async function () {
    await render(<template><Icon @icon={{ArrowUp}} @label="Back to top" /></template>)
    const icon = new IconHarness()
    await icon.attributeOf('element', 'role').should.equal('img')
    await icon.attributeOf('element', 'aria-hidden').should.be.null()
    await icon.read('label').should.equal('Back to top')
    await icon.read('isDecorative').should.be.false()
    await a11yAudit()
  })

  test('it takes an icon as its elements alone, as later lucide versions export them', async function () {
    const plus: IconNode = [
      ['path', { d: 'M5 12h14' }],
      ['path', { d: 'M12 5v14' }],
    ]
    await render(<template><Icon @icon={{plus}} /></template>)
    await the(tags(new IconHarness().element)).should.eql(['path', 'path'])
    await a11yAudit()
  })
})
