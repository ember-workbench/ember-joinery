import { click } from '@ember/test-helpers'
import { HoverCardHarness } from '@ember-joinery/test-support'

/** The outline: a bar for each turn on its trigger, and an entry for each in its card. */
export class Outline extends HoverCardHarness {
  /** The `data-current` of each bar, in order. */
  get bars(): (string | null)[] {
    return Array.from(this.trigger.querySelectorAll('[data-current]')).map(bar =>
      bar.getAttribute('data-current'),
    )
  }

  get entries(): HTMLButtonElement[] {
    return Array.from(this.content?.querySelectorAll('button') ?? [])
  }

  get entryTexts(): string[] {
    return this.entries.map(entry => entry.textContent!.trim())
  }

  async jumpTo(index: number): Promise<void> {
    await click(this.entries[index]!)
  }
}
