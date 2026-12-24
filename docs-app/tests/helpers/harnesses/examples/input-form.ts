import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The rendered example: the form, with its labels and its inputs. */
export class Example extends Harness {
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  get form(): HTMLFormElement {
    return this.element.querySelector('form')!
  }

  /** The text of each field label in the form, in order. */
  get labels(): string[] {
    return [...this.form.querySelectorAll('[data-slot="field-label"]')].map(label =>
      label.textContent!.trim(),
    )
  }

  get name(): HTMLInputElement | null {
    return this.form.querySelector('#form-name')
  }

  get email(): HTMLInputElement | null {
    return this.form.querySelector('#form-email')
  }

  get phone(): HTMLInputElement | null {
    return this.form.querySelector('#form-phone')
  }
}
