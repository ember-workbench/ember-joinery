import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebChat from 'docs-app/examples/web-chat'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-chat'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-chat', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the conversations, one conversation and its details', async function () {
    await render(<template><WebChat /></template>)
    const app = new Shell()
    await app.read('isFullscreen').should.be.true()
    await app.attributeOf('sidebar', 'aria-label').should.equal('Chats')
    await app.textOf('sidebar').should.include('Lanternworks')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)

    await app
      .read('channelNames')
      .should.eql([
        'general',
        'design',
        'support',
        'launch',
        'Mateo Rossi',
        'Aiko Sato',
        'Lena Fischer',
      ])
    await app.attributeOf(app.channel('general'), 'aria-current').should.equal('page')
    // a conversation shows its unread count
    await app.textOf(app.channel('design')).should.include('3')
    await app.textOf('conversationTitle').should.include('general')

    await app.scroller.settle()
    await app.scroller.read('label').should.equal('Messages in general')
    await app.read('messages').should.have.length(14)
    // new messages are announced
    await app.scroller.attributeOf('content', 'role').should.equal('log')
    await app.messages[0]!.read('align').should.equal('start')
    // the user's own messages are at the end
    await app.messages[3]!.read('align').should.equal('end')

    await app.send('The plants are watered.')
    // the composer adds a message
    await app.read('messages').should.have.length(15)
    await app.messages[14]!.read('text').should.include('The plants are watered.')
    await app.messages[14]!.read('align').should.equal('end')
    // the composer is empty again
    await app.composer.read('value').should.equal('')

    await app.inspector.read('isOpen').should.be.true()
    await app.inspector.read('label').should.equal('Conversation details')
    await app.inspector.textOf('pane').should.include('News for the whole company.')
    await app.inspector.textOf('pane').should.include('Members (5)')
    await a11yAudit()

    await app.locate(app.channel('design')).click()
    await app.attributeOf(app.channel('design'), 'aria-current').should.equal('page')
    await app.textOf('conversationTitle').should.include('design')
    await app.scroller.settle()
    await app.read('messages').should.have.length(5)
    await app.inspector.textOf('pane').should.include('Members (3)')

    await app.inspector.toggle()
    // the trigger closes the details
    await app.inspector.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('on a phone: a tab bar, and the Chats tab is a stack', async function () {
    const app = new Shell({ within: await phoneFrame('web-chat') })
    // no sidebar
    await the(app.has('sidebar')).should.be.false()
    // the tab bar is in the footer
    await app.read('tabBarInFooter').should.be.true()
    await app.tabs.read('labels').should.eql(['Chats', 'Mentions', 'Search', 'You'])
    await app.tabs.read('current').should.equal('Chats')
    await app.tabs.read('badgeOf', 'Mentions').should.equal('2')
    await app.bar.read('title').should.equal('Chats')
    await app.stack.read('depth').should.equal(0)
    // the Chats tab is the list of conversations
    await app.read('channels').should.have.length(7)
    // a 44px target
    await the((await app.boxOf(app.channel('support'))).height >= 44).should.be.true()

    await app.locate(app.channel('support')).click()
    // a conversation is on the stack
    await app.stack.read('depth').should.equal(1)
    await app.textOf('conversationTitle').should.include('support')
    await app.stack.read('backLabel').should.equal('Chats')
    await app.scroller.settle()
    await app.read('messages').should.have.length(4)
    await app.read('count', 'h1').should.equal(1)

    await waitUntil(() => app.inspector.isCompact)
    // the details are a sheet, closed
    await app.inspector.read('isOpen').should.be.false()
    await app.inspector.toggle()
    await app.inspector.sheet.read('isOpen').should.be.true()
    await app.inspector.sheet.close()

    await app.stack.back()
    await app.stack.read('depth').should.equal(0)
    // back returns to the list
    await app.bar.read('title').should.equal('Chats')

    await app.tabs.select('Mentions')
    await app.tabs.read('current').should.equal('Mentions')
    await app.bar.read('title').should.equal('Mentions')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the sidebar is on the right, and the details are on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebChat /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const nav = await app.boxOf('sidebar')
    const content = await app.inspector.boxOf('content')
    const pane = await app.inspector.boxOf('pane')
    // the sidebar starts where the conversation ends
    await the(nav.left >= content.right - 1).should.be.true()
    // the details end where the conversation starts
    await the(pane.right <= content.left + 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebChat /></div>
      </template>,
    )
    // the bar blurs the messages under it
    await new Shell()
      .styleOf('conversationBar', 'backdrop-filter', '::before')
      .should.include('blur')
    // the sidebar is a material
    await new Shell().classesOf('sidebar').should.include('jn-material')
    // the details are a material
    await new Shell().inspector.classesOf('pane').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebChat /></template>)
    // no glass without the attribute
    await new Shell().styleOf('conversationBar', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-chat | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the inspector trigger goes to the rail, and comes back without it', async function () {
    await render(<template><WebChat /></template>)
    const app = new Shell()
    const bar = new Region(() => app.conversationBar)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controlNames').should.eql(['Toggle the details'])
    // the conversation has no main actions
    await app.shellToolbar.read('items').should.eql([])
    // the bar has no trigger
    await bar.read('buttons').should.eql([])
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    // back in the bar
    await bar.read('buttons').should.eql(['Toggle the details'])
  })
})
