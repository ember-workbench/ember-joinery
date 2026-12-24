import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { modifier } from 'ember-modifier'

/** A frame of more than this many ms is a late frame: one frame of a 60 Hz screen is 16.7 ms. */
const LATE = 20
/** How many frames with no motion end the record of a tap. */
const STILL = 4

/** Whether the address asks for the report: `?frames=1`. */
const asked = () => new URLSearchParams(globalThis.location?.search ?? '').has('frames')

/** A motion with an end: not a loop, and not a scroll timeline. */
const moving = (): Animation[] =>
  document.getAnimations().filter(animation => {
    const end = animation.effect?.getComputedTiming().endTime
    return (
      animation.playState === 'running' &&
      animation.timeline === document.timeline &&
      Number.isFinite(Number(end))
    )
  })

const nameOf = (element: Element | null | undefined): string =>
  (element?.getAttribute('aria-label') ?? element?.textContent ?? '').replace(/\s+/g, ' ').trim()

/**
 * The frame times of each tap, on the device itself. With `?frames=1` in the address, it
 * records each press of a button or a tab: the time from the press to the first frame in which
 * a motion has moved, the longest time between two frames of the motion, and how many frames
 * were late. It shows the lines in the page, with a button that copies them. It sends nothing.
 *
 * It is a tool for the example, not a part of the shell. With no `frames` in the address it
 * renders nothing and listens to nothing.
 */
export default class FrameReport extends Component {
  @tracked lines: string[] = []
  @tracked copied = false

  readonly isOn = asked()

  get text(): string {
    return this.lines.join('\n')
  }

  /** Records the frames from one press until nothing moves. */
  record(control: string, pressed: number): void {
    let last: number | undefined
    let first: number | undefined
    let worst = 0
    let late = 0
    let frames = 0
    let still = 0
    let seen = false
    const frame = (now: number) => {
      const motions = moving()
      if (motions.length > 0) {
        if (seen && last !== undefined) {
          const time = now - last
          worst = Math.max(worst, time)
          if (time > LATE) late++
          frames++
        }
        seen = true
        if (first === undefined && motions.some(motion => Number(motion.currentTime) > 0)) {
          first = now - pressed
        }
      }
      still = motions.length === 0 ? still + 1 : 0
      last = now
      if ((seen && still >= STILL) || (!seen && now - pressed > 500)) {
        const round = (value: number | undefined) =>
          value === undefined ? 'n/a' : String(Math.round(value * 10) / 10)
        this.lines = [
          ...this.lines,
          `${control}: delay ${round(first)} ms, worst frame ${round(worst)} ms, late ${late} of ${frames}`,
        ]
        return
      }
      requestAnimationFrame(frame)
    }
    requestAnimationFrame(frame)
  }

  /** Listens for each press: in the strip the press has no target, so the click names the control. */
  listen = modifier(() => {
    let pressed = 0
    const up = (event: PointerEvent) => (pressed = event.timeStamp)
    const click = (event: MouseEvent) => {
      const control = (event.target as Element).closest('button, [role="tab"]')
      if (!control || control.closest('[data-frame-report]')) return
      // The press is the start. A click with no press before it (a keyboard) starts at the click.
      this.record(nameOf(control), event.timeStamp - pressed < 700 ? pressed : event.timeStamp)
    }
    document.addEventListener('pointerup', up, true)
    document.addEventListener('click', click, true)
    return () => {
      document.removeEventListener('pointerup', up, true)
      document.removeEventListener('click', click, true)
    }
  })

  copy = async (): Promise<void> => {
    await navigator.clipboard.writeText(`${navigator.userAgent}\n${this.text}`)
    this.copied = true
  }

  clear = (): void => {
    this.lines = []
    this.copied = false
  }

  <template>
    {{#if this.isOn}}
      <section
        aria-label="Frame times"
        class="fixed bottom-2 left-2 z-60 max-h-2/5 w-72 overflow-auto rounded-xl border border-border bg-background/90 p-2 text-xs"
        data-frame-report
        {{this.listen}}
      >
        <div class="mb-1 flex items-center gap-2">
          <b>Frame times</b>
          <button type="button" class="ms-auto underline" {{on "click" this.copy}}>{{if
              this.copied
              "Copied"
              "Copy"
            }}</button>
          <button type="button" class="underline" {{on "click" this.clear}}>Clear</button>
        </div>
        <pre class="m-0 whitespace-pre-wrap" data-frame-report-lines>{{if
            this.lines.length
            this.text
            "Press a control. Each press adds a line."
          }}</pre>
      </section>
    {{/if}}
  </template>
}
