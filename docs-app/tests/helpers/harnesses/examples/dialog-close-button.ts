import { ButtonHarness, DialogHarness, InputHarness, child } from '@ember-joinery/test-support'

/** The share dialog: a page object, with its link and its own Close button declared. */
export class ShareDialog extends DialogHarness {
  @child(InputHarness) declare link: InputHarness

  /** The footer's Close, a Button of the example's own (not the corner's, also "Close"). */
  get footerClose(): ButtonHarness {
    return this.findAll(ButtonHarness).find(
      button => button.text === 'Close' && button.element !== this.closeButton,
    )!
  }

  /** The layout width of the link's label. */
  get labelWidth(): number {
    return this.content!.querySelector('label')!.offsetWidth
  }
}
