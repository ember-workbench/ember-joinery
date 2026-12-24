import type { TOC } from '@ember/component/template-only'
import { Progress } from '@ember-joinery/ember'

const percent = (step: number, count: number) => (step / count) * 100

/**
 * Where the user is in the flow: a progress bar, and "Step 2 of 4". The text is a polite live
 * region (`role="status"`), so a screen reader says it when the step changes.
 */
const StepIndicator: TOC<{
  Args: {
    /** The step that shows, from 1. */
    step: number
    count: number
  }
  Element: HTMLDivElement
}> = <template>
  <div class="flex flex-col gap-2" ...attributes>
    <Progress @value={{percent @step @count}} aria-label="Setup progress" />
    <p role="status" class="m-0 text-sm text-muted-foreground">Step {{@step}} of {{@count}}</p>
  </div>
</template>

export default StepIndicator
