import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ButtonHarness, InspectorHarness } from '@ember-joinery/test-support'
import InspectorBreakpoints from 'docs-app/examples/inspector-breakpoints'

/** The report: a page object, with the chips in its content. */
class Report extends InspectorHarness {
  /** A chip in the content, by its place. */
  chip(index: number): ButtonHarness {
    return new ButtonHarness({ within: this.content, index: index + 1 })
  }
}

module('Example | inspector-breakpoints', function (hooks) {
  setupRenderingTest(hooks)

  test('compact: chips show the facts, and the pane is a sheet from the bottom', async function () {
    await render(
      <template>
        <div style="width: 400px"><InspectorBreakpoints /></div>
      </template>,
    )
    const report = new Report()

    await report.read('layout').should.equal('compact')
    await report.read('isOpen').should.be.false()
    await report.chip(0).click()
    await report.read('isOpen').should.be.true()
    await report.sheet.read('side').should.equal('bottom')
    await report.read('title').should.equal('Document')
    await a11yAudit()
    await report.close()
    await report.read('isOpen').should.be.false()
  })

  test('medium: a chip opens the pane in a sheet from the side', async function () {
    await render(
      <template>
        <div style="width: 800px"><InspectorBreakpoints /></div>
      </template>,
    )
    const report = new Report()

    await report.read('layout').should.equal('medium')
    await report.chip(1).click()
    await report.sheet.read('side').should.equal('right')
    await report.read('label').should.equal('Document')
    await a11yAudit()
    await report.close()
    await report.chip(1).isFocusedAt().should.be.true()
  })

  test('expanded: the pane is beside the content, with no chips', async function () {
    await render(
      <template>
        <div style="width: 1200px"><InspectorBreakpoints /></div>
      </template>,
    )
    const report = new Report()

    await report.read('layout').should.equal('expanded')
    await report.read('isOpen').should.be.true()
    await report.tagNameOf('pane').should.equal('aside')
    await report.textOf('content').should.include('The layout is expanded.')
    await a11yAudit()
  })
})
