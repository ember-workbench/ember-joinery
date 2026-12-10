import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import IpadosInspector from 'docs-app/examples/ipados-inspector'
import { Storyboard, phoneFrame } from 'docs-app/tests/helpers/harnesses/examples/ipados-inspector'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | ipados-inspector', function (hooks) {
  setupRenderingTest(hooks)

  test('the tablet layout: a document, and an inspector at the end', async function () {
    await render(<template><IpadosInspector /></template>)
    const inspector = new Storyboard('storyboard')
    await inspector.read('isCompact').should.be.false()
    await inspector.read('isOpen').should.be.true()
    await inspector.tagNameOf('pane').should.equal('aside')
    await inspector.read('label').should.equal('Frame')
    await inspector.attributeOf('storyboard', 'aria-label').should.equal('Storyboard')
    await inspector.bar.read('title').should.equal('Harbour lights')
    await inspector.bar.tagNameOf('titleElement').should.equal('h1')
    await inspector.bar.read('isSticky').should.be.true()
    // the trigger is in the bar
    await the(inspector.bar.trailing!.contains(inspector.trigger)).should.be.true()
    await inspector.read('titles').should.have.length(24)
    // the frames scroll below the bar
    await inspector.read('contentScrolls').should.be.true()
    await inspector.read('selected').should.equal('1')
    await inspector.read('title').should.equal('Frame 1')
    await inspector.titleField.read('label').should.equal('Title')
    await inspector.titleField.read('value').should.equal('Fog over the harbour')
    await a11yAudit()

    await inspector.select(2)
    await inspector.read('selected').should.equal('2')
    await inspector.read('title').should.equal('Frame 2')
    await inspector.titleField.read('value').should.equal('The lighthouse')
    await inspector.titleField.fillIn('The lamp room')
    // the document changes at once
    await the(inspector.titles[1]).should.equal('The lamp room')
    await inspector.shot.read('value').should.eql(['Wide'])
    await inspector.shot.toggle('Close')
    await inspector.textOf(inspector.frames[1]!).should.include('Close')
    await a11yAudit()

    await inspector.toggle()
    await inspector.read('isOpen').should.be.false()
    await inspector.read('pane').should.be.null()
    await inspector.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await a11yAudit()
    await inspector.toggle()
    // the selection stays
    await inspector.read('title').should.equal('Frame 2')
  })

  test('on a phone: the inspector is a sheet', async function () {
    const page = await phoneFrame('ipados-inspector')
    const inspector = new Storyboard({ within: page })
    await waitUntil(() => inspector.isCompact)
    // closed at the start
    await inspector.read('isOpen').should.be.false()
    // A button's size is a transition (`transition-all`), so this waits for its end.
    await waitUntil(() => inspector.triggerHeight >= 44)
    // a touch target
    await the((await inspector.boxOf('trigger')).width >= 44).should.be.true()
    await inspector.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')

    await inspector.select(3)
    await inspector.open()
    await inspector.sheet.read('isOpen').should.be.true()
    await inspector.sheet.read('side').should.equal('bottom')
    await inspector.read('label').should.equal('Frame')
    await inspector.read('title').should.equal('Frame 3')
    await inspector.titleField.read('value').should.equal('Mira opens the shutters')
    await inspector.titleField.fillIn('Mira opens the window')
    await the(inspector.titles[2]).should.equal('Mira opens the window')

    await inspector.sheet.close()
    await inspector.read('isOpen').should.be.false()
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the inspector is on the left of the document', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><IpadosInspector /></DirectionProvider>
      </template>,
    )
    const inspector = new Storyboard()
    const pane = await inspector.boxOf('pane')
    const content = await inspector.boxOf('content')
    // the document starts where the inspector ends
    await the(pane.right <= content.left + 1).should.be.true()
    const trigger = await inspector.boxOf('trigger')
    // the trigger is at the end
    await the(trigger.right < content.left + content.width / 2).should.be.true()
    await a11yAudit()
  })

  test('glass: the bar and the inspector are materials', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><IpadosInspector /></div>
      </template>,
    )
    const inspector = new Storyboard()
    await inspector.bar.styleOf('element', 'backdrop-filter', '::before').should.include('blur')
    await inspector.styleOf('pane', 'backdrop-filter', '::before').should.include('blur')
    inspector.dropGlass()
    await inspector.bar.styleOf('element', 'content', '::before').should.equal('none')
    // opaque
    await inspector.styleOf('pane', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | ipados-inspector | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the inspector trigger is in the rail, and in the bar without it', async function () {
    await render(<template><IpadosInspector /></template>)
    const inspector = new Storyboard('storyboard')
    await inspector.read('hasShellToolbar').should.be.true()
    await inspector.shellToolbar.read('controls').should.have.length(1)
    await new Region(() => inspector.shellToolbar.controls[0]!)
      .read('holds', inspector.trigger)
      .should.be.true()
    // the bar has no trailing part
    await inspector.bar.read('trailing').should.be.null()
    await inspector.toggle()
    await inspector.read('isOpen').should.be.false()
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await inspector.read('hasShellToolbar').should.be.false()
    await new Region(() => inspector.bar.trailing).read('holds', inspector.trigger).should.be.true()
    await a11yAudit()
  })
})
