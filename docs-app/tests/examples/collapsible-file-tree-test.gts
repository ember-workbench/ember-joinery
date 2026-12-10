import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import CollapsibleFileTree from 'docs-app/examples/collapsible-file-tree'
import {
  FileTree,
  TOP_FILES,
} from 'docs-app/tests/helpers/harnesses/examples/collapsible-file-tree'

module('Example | collapsible-file-tree', function (hooks) {
  setupRenderingTest(hooks)

  test('folders open into their files, one level at a time', async function () {
    await render(<template><CollapsibleFileTree /></template>)
    const tree = new FileTree()
    await tree.read('size').should.equal('sm')
    await the(tree.tabs.tabValues.map(value => tree.tabs.label(value))).should.eql([
      'Explorer',
      'Outline',
    ])
    await tree.tabs.read('selected').should.equal('explorer')
    // the list is w-full, across the header
    await tree.read('tabListWidth').should.equal(tree.headerInnerWidth)

    await tree.read('folders').should.eql(['components', 'lib', 'hooks', 'types', 'public'])
    await tree.read('files').should.eql(TOP_FILES)

    const components = tree.folder('components')
    await components.read('isOpen').should.be.false()
    // the chevron points right
    await tree.styleOf(tree.chevronOf('components'), 'rotate').should.equal('none')
    await components.open()
    await components.read('isOpen').should.be.true()
    // It turns with transition-transform; read where the turn ends.
    tree.finishTurn('components')
    // and down once it is open
    await tree.styleOf(tree.chevronOf('components'), 'rotate').should.equal('90deg')
    await tree.read('folders').should.eql(['components', 'ui', 'lib', 'hooks', 'types', 'public'])
    await tree.read('files').should.eql(['login-form.tsx', 'register-form.tsx', ...TOP_FILES])
    // ml-5
    await components.styleOf('content', 'margin-left').should.equal('20px')

    await tree.folder('ui').open()
    await the(tree.files.slice(0, 6)).should.eql([
      'button.tsx',
      'card.tsx',
      'dialog.tsx',
      'input.tsx',
      'select.tsx',
      'table.tsx',
    ])

    await components.close()
    // closing a folder hides what is in it
    await tree.read('files').should.eql(TOP_FILES)
    await a11yAudit()
  })

  test("in Lyra, a folder's content is indented less, as upstream's style-lyra:ml-4", async function () {
    await render(
      <template>
        <div data-style="lyra"><CollapsibleFileTree /></div>
      </template>,
    )
    const tree = new FileTree()
    const lib = tree.folder('lib')
    await lib.open()
    await the(tree.files.slice(0, 3)).should.eql(['utils.ts', 'cn.ts', 'api.ts'])
    // ml-4
    await lib.styleOf('content', 'margin-left').should.equal('16px')
    await a11yAudit()
  })
})
