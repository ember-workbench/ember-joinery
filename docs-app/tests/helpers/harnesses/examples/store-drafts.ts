import { fillIn } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** One reply box: its text, and the count its draft keeps. */
export class ReplyHarness extends Harness {
  static component = 'reply'

  get count() {
    return this.part('count').textContent!.trim()
  }

  async write(text: string) {
    await fillIn(this.part('text'), text)
  }
}
