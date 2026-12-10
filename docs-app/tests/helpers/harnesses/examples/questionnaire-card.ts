import { QuestionnaireHarness } from '@ember-joinery/test-support'

/** A questionnaire in a card, with the title of each item and the id that names the item. */
export class CardQuestionnaire extends QuestionnaireHarness {
  /** The title of the item `name`, or of the active item. */
  titleOf(name: string | null = this.activeItem): HTMLElement {
    return this.item(name).querySelector<HTMLElement>('[data-slot="questionnaire-title"]')!
  }

  titleId(name: string | null = this.activeItem): string {
    return this.titleOf(name).id
  }

  /** The id in the `aria-labelledby` of the item `name`. */
  labelledBy(name: string): string | null {
    return this.item(name).getAttribute('aria-labelledby')
  }
}
