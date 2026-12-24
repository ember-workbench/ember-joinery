import { Harness } from '@ember-joinery/test-support'

/** The page's `<body>`, which a scroll lock marks. */
export class BodyHarness extends Harness {
  override get element(): HTMLElement {
    return document.body
  }
}
