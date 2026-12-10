import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { focus, render, triggerKeyEvent, waitUntil, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebMail from 'docs-app/examples/web-mail'
import { phoneFrame, Shell } from 'docs-app/tests/helpers/harnesses/examples/web-mail'
import { Region } from 'docs-app/tests/helpers/harnesses/examples/region'

module('Example | web-mail', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: the mailboxes, the messages and one message', async function () {
    await render(<template><WebMail /></template>)
    const app = new Shell()
    await app.read('isFullscreen').should.be.true()
    await app.textOf('header').should.include('Postbox')
    await app.read('count', 'main').should.equal(1)
    await app.read('count', 'h1').should.equal(1)
    await app.read('title').should.equal('Inbox')

    await app.split.read('isCompact').should.be.false()
    await app.split.read('columnNames').should.eql(['sidebar', 'content', 'detail'])
    // each line between two columns moves
    await app.split.read('separators').should.have.length(2)
    await app
      .read('mailboxTitles')
      .should.eql(['Inbox', 'Drafts', 'Sent', 'Archive', 'Trash', 'Work', 'Travel', 'Receipts'])
    await app.attributeOf(app.mailbox('Inbox'), 'aria-current').should.equal('page')
    // the folder shows its unread count
    await app.textOf(app.mailbox('Inbox')).should.include('3')

    await app.attributeOf('list', 'aria-label').should.equal('Messages')
    await app.read('options').should.have.length(12)
    await app.read('selected').should.equal('Contract draft for review')
    await app.read('subject').should.equal('Contract draft for review')

    await app.locate(app.options[3]!).click()
    // a click shows the message
    await app.read('subject').should.equal('Receipt for your order 48213')

    await app.unread.click()
    // the filter leaves the unread messages
    await app.read('options').should.have.length(3)
    await app.unread.click()
    await app.search.fillIn('lisbon')
    // the search filters the messages
    await app.read('options').should.have.length(1)
    await app.search.clear()

    await app.locate(app.mailbox('Travel')).click()
    await app.read('title').should.equal('Travel')
    // a label is a mailbox too
    await app.read('options').should.have.length(3)
    await app.read('subject').should.equal('Your booking to Lisbon is confirmed')

    const before = app.split.widthOf('content')
    await app.split.pressSeparator(1, 'ArrowRight')
    // the arrow keys move a divider
    await the(app.split.widthOf('content') > before).should.be.true()

    await app.reply.fillIn('Thank you.')
    await app.send.click()
    await app.textOf('replyStatus').should.include('Reply sent')
    await a11yAudit()
  })

  test('the keyboard: the arrows move the selection in the list, and in the toolbar', async function () {
    await render(<template><WebMail /></template>)
    const app = new Shell()
    // the list is one tab stop
    await app.read('tabStops').should.have.length(1)

    await focus(app.options[0]!)
    await triggerKeyEvent(app.list, 'keydown', 'ArrowDown')
    await app.read('selected').should.equal('Your booking to Lisbon is confirmed')
    // the message follows
    await app.read('subject').should.equal('Your booking to Lisbon is confirmed')
    // focus moves with the selection
    await app.isFocusedAt(app.options[1]!).should.be.true()
    await app.read('tabStops').should.eql([app.options[1]!])

    await triggerKeyEvent(app.list, 'keydown', 'End')
    await app.read('selected').should.equal('Lunch on Friday?')
    await triggerKeyEvent(app.list, 'keydown', 'ArrowDown')
    // the selection stops at the end
    await app.read('selected').should.equal('Lunch on Friday?')
    await triggerKeyEvent(app.list, 'keydown', 'ArrowUp')
    await app.read('selected').should.equal('Welcome to the platform team')
    await triggerKeyEvent(app.list, 'keydown', 'Home')
    await app.read('selected').should.equal('Contract draft for review')

    await app.toolbar.read('label').should.equal('Message actions')
    await app.toolbar
      .read('labels')
      .should.eql(['Reply', 'Reply all', 'Forward', 'Archive', 'Delete', 'Mark as unread'])
    await app.toolbar.focus()
    await app.toolbar.press('ArrowRight')
    await app.toolbar.read('focusedLabel').should.equal('Reply all')
    await a11yAudit()
  })

  test('on a phone: a stack of the mailboxes, the messages and the message', async function () {
    const app = new Shell({ within: await phoneFrame('web-mail') })
    await waitUntil(() => app.split.isCompact)
    // the mailboxes are the first screen
    await app.split.read('compactColumn').should.equal('sidebar')
    await app.split.read('backButton').should.be.null()
    // a 44px target
    await the((await app.boxOf(app.mailbox('Sent'))).height >= 44).should.be.true()

    await app.locate(app.mailbox('Sent')).click()
    // a mailbox shows its messages
    await app.split.read('compactColumn').should.equal('content')
    await app.read('title').should.equal('Sent')
    await app.read('options').should.have.length(2)

    await app.locate(app.options[1]!).click()
    // a message shows in its own screen
    await app.split.read('compactColumn').should.equal('detail')
    await app.read('subject').should.equal('Booking request for June')

    await app.split.back()
    // back returns to the messages
    await app.split.read('compactColumn').should.equal('content')
    // The button's size has a transition, so the frame's new width takes a moment to show.
    await waitUntil(() => app.backButtonHeight >= 44)
    // a 44px target
    await the((await app.split.boxOf('backButton')).height >= 44).should.be.true()
    await app.split.back()
    // and then to the mailboxes
    await app.split.read('compactColumn').should.equal('sidebar')
    // axe doesn't enter the frame; the frame around it is audited here, the shell above.
    await a11yAudit()
  })

  test('right to left: the mailboxes are on the right, then the messages, then the message', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebMail /></DirectionProvider>
      </template>,
    )
    const app = new Shell()
    const mailboxes = await app.split.boxOf('sidebar')
    const messages = await app.split.boxOf('content')
    const message = await app.split.boxOf('detail')
    // the mailboxes start where the messages end
    await the(mailboxes.left >= messages.right - 1).should.be.true()
    // the messages start where the message ends
    await the(messages.left >= message.right - 1).should.be.true()
    await a11yAudit()
  })

  test('glass where the app asks for it, and opaque where it does not', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebMail /></div>
      </template>,
    )
    // the header is glass
    await new Shell().styleOf('header', 'backdrop-filter', '::before').should.include('blur')
    // the mailboxes are a material
    await new Shell().split.classesOf('sidebar').should.include('jn-material')
    await a11yAudit()

    await render(<template><WebMail /></template>)
    // no glass without the attribute
    await new Shell().styleOf('header', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-mail | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  // Open in landscape, the page is 867px wide: the shell shows its columns, and the strip has the rail.
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.openLandscape)

  test('the mailboxes toggle and Compose go to the rail, and come back without it', async function () {
    await render(<template><WebMail /></template>)
    const app = new Shell()
    const header = new Region(() => app.header)
    const split = new Region(() => app.split.element)
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controlNames').should.eql(['Toggle the mailboxes'])
    await app.shellToolbar.read('itemNames').should.eql(['Compose'])
    await header.read('buttons').should.not.include('Compose')
    await split.read('buttons').should.not.include('Toggle the mailboxes')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await header.read('buttons').should.include('Compose')
    await split.read('buttons').should.include('Toggle the mailboxes')
  })
})
