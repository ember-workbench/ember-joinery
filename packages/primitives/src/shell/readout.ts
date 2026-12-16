import { modifier } from 'ember-modifier'

/** How often the readout reads the shell again, in ms. */
const READOUT_INTERVAL = 500

/**
 * One line that says what the rail of a shell holds, for a screenshot from a real device:
 *
 *   rail closedPortrait page in382 out466 | main*:5@400,216/v1 menu:2@400,216/h1
 *
 * After `rail`: the posture, the surface on top (`page` for none), and `innerWidth` and
 * `outerWidth` of the window. Then each rail set: its name, `*` when it is on, the number of
 * its buttons, the left and the top of its first button, and its visibility (`v` or `h`) and
 * opacity. It reads the DOM and the window, not the machine: it says what the device has.
 */
export function railReadout(shell: HTMLElement | null, view: Window): string {
  const sets = Array.from(
    (shell ?? view.document).querySelectorAll<HTMLElement>('[data-jn-rail-set]'),
    set => {
      const buttons = set.querySelectorAll('button')
      const first = buttons[0]?.getBoundingClientRect()
      const style = view.getComputedStyle(set)
      const on = set.hasAttribute('data-on') ? '*' : ''
      const place = first ? `@${Math.round(first.left)},${Math.round(first.top)}` : ''
      return `${set.dataset['jnRailSet']}${on}:${buttons.length}${place}/${style.visibility[0]}${style.opacity}`
    },
  )
  const { posture, surface = 'page' } = shell?.dataset ?? {}
  return `rail ${posture} ${surface} in${view.innerWidth} out${view.outerWidth} | ${sets.join(' ')}`
}

/**
 * Writes `railReadout` of the shell around the element as its text, now and then each 500 ms.
 * The timer stops when the element goes. It is a debug aid: the tests do not wait for it.
 */
export const shellReadout = modifier((element: HTMLElement) => {
  const view = element.ownerDocument.defaultView
  if (!view) return
  const read = () => {
    element.textContent = railReadout(element.closest<HTMLElement>('[data-jn-app-shell]'), view)
  }
  read()
  const timer = view.setInterval(read, READOUT_INTERVAL)
  return () => view.clearInterval(timer)
})
