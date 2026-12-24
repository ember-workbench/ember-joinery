import { click } from '@ember/test-helpers'
import { ButtonHarness, SplitViewHarness } from '@ember-joinery/test-support'

/** The mail view: a page object, with its mailboxes and its messages. */
export class Mail extends SplitViewHarness {
  /** The button of the mailbox with this name, in the sidebar. */
  mailbox(name: string): ButtonHarness {
    const mailbox = this.findAll(ButtonHarness).find(button => button.text === name)
    if (!mailbox) throw new Error(`no mailbox "${name}"`)
    return mailbox
  }

  /** Opens the message with this subject, from the list in the content column. */
  async openMessage(subject: string): Promise<void> {
    const message = [...this.content.querySelectorAll<HTMLElement>('li button')].find(button =>
      button.textContent?.includes(subject),
    )
    if (!message) throw new Error(`no message "${subject}"`)
    await click(message)
  }
}
