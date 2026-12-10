import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import MessageHeaderFooter from 'docs-app/examples/message-header-footer'
import { ChatMessage } from 'docs-app/tests/helpers/harnesses/examples/message-header-footer'

module('Example | message-header-footer', function (hooks) {
  setupRenderingTest(hooks)

  test("a sender's name above one message, and a read status below the other", async function () {
    await render(<template><MessageHeaderFooter /></template>)
    const [olivia, mine] = ChatMessage.findAll()

    await olivia!.read('headerText').should.equal('Olivia')
    await olivia!.read('footerText').should.equal('')
    await olivia!.bubbles[0]!.read('text').should.equal('I already checked the logs.')

    await mine!.read('align').should.equal('end')
    await mine!.read('headerText').should.equal('')
    await mine!.read('footerText').should.equal('Read Yesterday')
    // the footer follows the message to the end
    await the(flexAlignment(await mine!.styleOf('footer', 'justify-content'))).should.equal(
      'flex-end',
    )
    await mine!.styleOf('footer', 'font-weight').should.equal('500')
    // font-normal on the time
    await mine!.styleOf('time', 'font-weight').should.equal('400')
    await a11yAudit()
  })
})
