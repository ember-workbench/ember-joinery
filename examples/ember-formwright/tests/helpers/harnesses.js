import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The page that the app renders, with the plain elements that the tests read. */
export class PageHarness extends Harness {
  /** The test root. */
  get element() {
    return getRootElement()
  }

  /** The main heading of the page. */
  get heading() {
    return this.element.querySelector('h1')
  }

  /** The status message that the form shows after it saves. */
  get status() {
    return this.element.querySelector('[role="status"]')
  }

  /** The shadcn Field in a Formwright field's wrapper. */
  fieldIn(wrapper) {
    return wrapper.querySelector('[data-slot="field"]')
  }

  /** The shadcn FieldError in a Formwright field's wrapper. */
  errorIn(wrapper) {
    return wrapper.querySelector('[data-slot="field-error"]')
  }
}
