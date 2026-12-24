import { AlertDialogHarness } from '@ember-joinery/test-support'

/** The alert dialog, with the link in its description. */
export class DeleteChatDialog extends AlertDialogHarness {
  get descriptionLink(): HTMLAnchorElement | null {
    return this.description?.querySelector('a') ?? null
  }
}
