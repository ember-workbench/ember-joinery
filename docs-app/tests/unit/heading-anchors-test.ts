import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { ProseHarness } from 'docs-app/tests/helpers/harnesses/unit/heading-anchors'
import { linkHeadings } from 'docs-app/heading-anchors'

module('Unit | linkHeadings', function () {
  test('gives every h2 and h3 with an id a link to itself', async function () {
    const prose = new ProseHarness()
    linkHeadings(prose.element, '')
    await prose.attributeOf(prose.anchorOf('setup'), 'href').should.equal('#setup')
    await prose.attributeOf(prose.anchorOf('more'), 'href').should.equal('#more')
    await prose.locate('titleLink').should.be.absent()
    await prose.read('anchorCount').should.equal(2)
    await prose.attributeOf(prose.anchorOf('setup'), 'aria-label').should.equal('Link to “Setup”')
  })

  test("leaves an example's own headings alone", async function () {
    const prose = new ProseHarness()
    prose.addExample()
    linkHeadings(prose.element, '')
    await prose.locate(prose.linkIn('typography')).should.be.absent()
    await prose.read('anchorCount').should.equal(2)
  })

  test('scrolls to the heading the hash names', async function () {
    const prose = new ProseHarness()
    const scrolled: string[] = []
    prose.heading('more')!.scrollIntoView = () => scrolled.push('more')
    // it found the target
    await the(linkHeadings(prose.element, '#more')).should.be.true()
    await the(scrolled).should.eql(['more'])
  })

  test('ignores a hash that names nothing, and running twice adds one link', async function () {
    const prose = new ProseHarness()
    // not there (yet)
    await the(linkHeadings(prose.element, '#nothing')).should.be.false()
    linkHeadings(prose.element, '')
    await prose.read('anchorCount').should.equal(2)
  })
})
