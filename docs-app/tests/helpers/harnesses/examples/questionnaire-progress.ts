import { QuestionnaireHarness } from '@ember-joinery/test-support'

/** The questionnaire, with the segments of its progress. */
export class SegmentedQuestionnaire extends QuestionnaireHarness {
  get segments(): Element[] {
    return Array.from(this.progress.querySelectorAll('span.rounded-full'))
  }

  get filled(): Element[] {
    return this.segments.filter(segment => segment.classList.contains('bg-primary'))
  }
}
