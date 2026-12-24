import { click } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example: a profile, an Edit button, and the trapped panel it opens. */
export class ProfileEditorHarness extends Harness {
  static component = 'profile-editor'

  get summary() {
    return this.part('summary').textContent!.trim()
  }

  get editButton() {
    return this.part('edit')
  }

  get isOpen() {
    return this.queryPart('panel') !== null
  }

  field(name: 'name' | 'username' | 'cancel' | 'save') {
    return this.part(name)
  }

  async edit() {
    await click(this.editButton)
  }
}
