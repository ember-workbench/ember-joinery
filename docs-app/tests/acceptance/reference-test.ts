import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { ReferenceHarness } from 'docs-app/tests/helpers/harnesses/acceptance/reference'

/**
 * The Reference pages are generated from each package's type declarations (Kolay's TypeDoc
 * JSON, refined by api-docs.mjs): every public module, and opened, each export's docs.
 */
module('Acceptance | API reference', function (hooks) {
  setupApplicationTest(hooks)

  test("a component's arguments, blocks and element, and its doc comment", async function () {
    await visit('/reference/ember.md')
    const page = new ReferenceHarness()
    await page.waitForModules()
    await page.textOf('moduleCount').should.include('modules')
    // modules start closed
    await page.attributeOf(page.module('components/button'), 'open').should.be.null()
    // and empty
    await page.locate(page.exportIn('components/button', 'Button')).should.be.absent()
    await page.textOf(page.summaryOf('components/button')).should.include('Button, asButton')

    await page.open('components/button', 'Button', 'arguments')
    const button = page.exportIn('components/button', 'Button')!
    await page.textOf(page.kindOf(button)).should.equal('component')
    const args = page.argumentsOf(button)
    // the intersection of ButtonOptions and its own @as, merged
    await the([...args].sort()).should.eql(['@as', '@name', '@size', '@variant'])
    await page.waitForCommentCode(button)
    // the comment's example, as code
    await page.textOf(page.commentCodeOf(button)).should.include('<Button @variant="outline"')
    await page
      .textOf(page.importLineOf('components/button'))
      .should.equal("import { Button, asButton, buttonAttributes } from '@ember-joinery/ember'")
    await page.locate(page.exportNamed('asButton')).should.not.be.absent()
    await page.textOf(page.exportNamed('asButton')).should.include('PartModifier')
    await a11yAudit()
  })

  test("a harness's own members, and the harness it extends", async function () {
    await visit('/reference/test-support.md')
    const page = new ReferenceHarness()
    await page.waitForModules()
    await page.open('button', 'ButtonHarness', 'members')
    const harness = page.exportNamed('ButtonHarness')!
    await page.textOf(page.extendsOf(harness)).should.equal('extends Harness')
    const members = page.membersOf(harness)
    // its own members
    await the(members.includes('label') && members.includes('click')).should.be.true()
    // not the base Harness's
    await the(members.includes('part')).should.be.false()
    // a getter's comment
    await page.textOf(harness).should.include('Its accessible name')
    await a11yAudit()
  })

  test('an add-on: its components, and its harness from /test-support', async function () {
    await visit('/reference/carousel.md')
    const page = new ReferenceHarness()
    await page.waitForModules()
    await page
      .read('moduleIds')
      .should.eql(['components/carousel', 'embla', 'messages', 'test-support'])
    await page.open('test-support', 'CarouselHarness', 'declaration')
    await page
      .textOf(page.importLineOf('test-support'))
      .should.equal("import { CarouselHarness } from '@ember-joinery/carousel/test-support'")
    await a11yAudit()
  })

  test('the scene add-on: its component, its camera mapping and its harness', async function () {
    await visit('/reference/scene.md')
    const page = new ReferenceHarness()
    await page.waitForModules()
    await the(page.moduleIds).should.eql([
      'camera',
      'components/scene',
      'messages',
      'test-support',
      'webgl',
    ])
    await page.open('test-support', 'SceneHarness', 'declaration')
    await page
      .textOf(page.importLineOf('test-support'))
      .should.equal("import { SceneHarness } from '@ember-joinery/scene/test-support'")
    await a11yAudit()
  })

  test("an open module's import line is highlighted as TypeScript", async function () {
    await visit('/reference/carousel.md')
    const page = new ReferenceHarness()
    await page.waitForModules()
    // a closed module has no import line
    await page.locate(page.importLineOf('test-support')).should.be.absent()

    await page.open('test-support', 'CarouselHarness', 'declaration')
    // Shiki highlights the line
    await page.classesOf(page.importLineOf('test-support')).should.include('shiki')
    // the text of the line does not change
    await page
      .textOf(page.importLineOf('test-support'))
      .should.equal("import { CarouselHarness } from '@ember-joinery/carousel/test-support'")
    const tokens = page.importTokensOf('test-support')
    // the keyword is a token
    await the(tokens.includes('import')).should.be.true()
    // the second keyword is a token
    await the(tokens.includes('from')).should.be.true()
    await a11yAudit()
  })
})
