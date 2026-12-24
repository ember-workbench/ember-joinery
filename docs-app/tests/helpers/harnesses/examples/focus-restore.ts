import { click, focus } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The example: a list of tasks, each with a Done button that removes it. */
export class TaskListHarness extends Harness {
  static component = 'task-list'

  get tasks() {
    return this.values('task')
  }

  doneButton(task: string) {
    return this.part('done', task)
  }

  /** Presses a task's Done button, as a keyboard user would: focus it, then press it. */
  async complete(task: string) {
    await focus(this.doneButton(task))
    await click(this.doneButton(task))
  }
}
