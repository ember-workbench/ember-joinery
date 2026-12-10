import { DocumentHarness } from '@ember-joinery/test-support'
import { getRootElement } from '@ember/test-helpers'

/**
 * The page of the test: there is no component, so this reads the example's own elements.
 */
export class TypographyPage extends DocumentHarness {
  get quote(): HTMLElement {
    return getRootElement().querySelector<HTMLElement>('blockquote')!
  }
}
