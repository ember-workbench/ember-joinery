import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import MacosDocument from 'docs-app/examples/macos-document'
import { Shell, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/macos-document'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | macos-document', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a compact title bar, an editor, and a status bar with live messages', async function () {
    await render(<template><MacosDocument /></template>)
    const app = new Shell()
    await app.read('isFill').should.be.true()
    await app.bar.read('variant').should.equal('unified-compact')
    await app.bar.read('controls').should.equal('none')
    await app.bar.read('title').should.equal('release-notes.md')
    // the subtitle shows that it has changes
    await app.bar.read('subtitle').should.equal('Edited')
    // the editor is the body
    await the(app.body.contains(app.editor.element)).should.be.true()
    await app.editor.read('label').should.equal('Text of the document')
    // the editor has the full width
    await the(app.editorWidth >= app.bodyWidth - 1).should.be.true()
    await app.read('mainLandmarks').should.equal(1)
    await app.read('topHeadings').should.equal(1)

    await the(app.statusBar.contains(app.status.element)).should.be.true()
    await app.status.read('liveText').should.equal('Not saved')
    await app.save.attributeOf('element', 'aria-label').should.equal('Save')
    await app.save.click()
    // a live region says that it is saved
    await app.status.read('liveText').should.equal('Saved')
    await app.bar.read('subtitle').should.equal('')

    await app.editor.fillIn('Version 2.4\nFaster search')
    await app.bar.read('subtitle').should.equal('Edited')
    await app.status.read('liveText').should.equal('Not saved')
    // the place of the caret
    await the(app.status.items.includes('Line 2, Column 14')).should.be.true()

    await app.encoding.read('label').should.equal('Encoding')
    await app.encoding.read('valueText').should.equal('UTF-8')
    await app.encoding.select('utf-16')
    await app.encoding.read('valueText').should.equal('UTF-16')
    await a11yAudit()
  })

  test('on a phone: the window fills the screen, with controls that a finger can use', async function () {
    const page = await phoneFrame('macos-document')
    const app = new Shell({ within: page })
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.saveHeight >= 44)
    // a touch target of 44px
    await the((await app.save.boxOf()).height >= 44).should.be.true()
    await waitUntil(() => app.encodingHeight >= 44)
    // a touch target of 44px
    await the((await app.encoding.boxOf('trigger')).height >= 44).should.be.true()
    // as wide as the screen
    await the((await app.boxOf()).width).should.equal(375)

    await app.save.click()
    await app.status.read('liveText').should.equal('Saved')
    await app.editor.fillIn('Version 2.5')
    await app.bar.read('subtitle').should.equal('Edited')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the state of the document is on the right of the status bar', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><MacosDocument /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const leading = await app.status.boxOf('leading')
    const trailing = await app.status.boxOf('trailing')
    // the leading part starts where the trailing ends
    await the(leading.left >= trailing.right - 1).should.be.true()
    const title = await app.bar.boxOf('titleElement')
    const save = await app.save.boxOf()
    // the title is on the right of the action
    await the(title.left >= save.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><MacosDocument /></div>
      </template>,
    )
    // the title bar is glass
    await new Shell().bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    // the status bar is glass
    await new Shell().status
      .styleOf('element', 'backdrop-filter', '::before')
      .should.include('blur')
    await a11yAudit()

    await render(<template><MacosDocument /></template>)
    // no glass without the attribute
    await new Shell().bar.styleOf('element', 'content', '::before').should.equal('none')
    await new Shell().status.styleOf('element', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | macos-document | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('Save goes to the rail, and back to the title bar without it', async function () {
    await render(<template><MacosDocument /></template>)
    const app = new Shell()
    // the window renders the rail
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('itemNames').should.eql(['Save'])
    await app.bar.textOf('trailing').should.not.include('Save')
    await new Region(() => app.bar.element).read('hasLabel', 'Save').should.be.false()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    // back in the title bar
    await new Region(() => app.bar.trailing).read('hasLabel', 'Save').should.be.true()
  })
})
