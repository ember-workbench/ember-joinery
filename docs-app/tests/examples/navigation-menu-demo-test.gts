import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NavigationMenuHarness, pressKey, tab, the } from '@ember-joinery/test-support'
import NavigationMenuDemo from 'docs-app/examples/navigation-menu-demo'
import { DocsNavigation } from 'docs-app/tests/helpers/harnesses/examples/navigation-menu-demo'

module('Example | navigation-menu-demo', function (hooks) {
  setupRenderingTest(hooks)

  test('two triggers with their links, and a link with a trigger’s look', async function () {
    await render(<template><NavigationMenuDemo /></template>)
    const nav = new DocsNavigation()
    await nav.read('triggerLabels').should.eql(['Getting started', 'Components'])
    await nav.read('listLinks').should.eql(['Docs'])
    await nav.classesOf(nav.listLink('Docs')).should.include('jn-navigation-menu-trigger')
    await a11yAudit()

    const start = nav.item('Getting started')
    await start.hover()
    // the pointer resting on a trigger opens it
    await the(start.isOpen).should.be.true()
    await the(start.links).should.have.length(3)
    await nav.attributeOf(start.link('Introduction'), 'href').should.equal('/docs')
    await nav.textOf(start.link('Installation')).should.match(/How to install dependencies/)
    // in the viewport
    await the(nav.viewport!.contains(start.content)).should.be.true()
    await a11yAudit()

    const components = nav.item('Components')
    await components.hover()
    // moving to another trigger opens it at once
    await the(components.isOpen).should.be.true()
    await the(components.motion).should.equal('from-end')
    await nav
      .read('linkTitles', 'Components')
      .should.eql(['Alert Dialog', 'Hover Card', 'Progress', 'Scroll-area', 'Tabs', 'Tooltip'])
    await a11yAudit()
  })

  test('the keyboard: Enter, then Tab into the links, and Escape', async function () {
    await render(<template><NavigationMenuDemo /></template>)
    const nav = new NavigationMenuHarness()
    const start = nav.item('Getting started')
    await start.openWithKeyboard()
    await tab()
    // Tab goes into the content
    await nav
      .read('focused')
      .should.equal('Introduction Re-usable components built with Tailwind CSS.')
    await pressKey('ArrowDown')
    await nav.isFocusedAt(start.link('Installation')).should.be.true()
    await nav.pressEscape()
    await the(start.isOpen).should.be.false()
    await nav.isFocusedAt(start.trigger).should.be.true()
    await a11yAudit()
  })
})
