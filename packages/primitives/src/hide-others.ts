/** Puts back what `hideOthers` or `inertOthers` changed. */
export type Undo = () => void

export interface HideOthersOptions {
  /** Where to start: only what's inside it is hidden. Default the targets' `<body>`. */
  parent?: Element
}

type Targets = Element | ReadonlyArray<Element | null | undefined>

/** What a call sets on the elements that it hides. */
interface Marking {
  attribute: string
  value: string
  /** The attribute that says that a call hides the element. */
  marker: string
  /** Whether an element with this value of the attribute is hidden already. */
  isSet: (value: string | null) => boolean
  /** How many live calls hide each element. */
  counts: WeakMap<Element, number>
  /** Elements that had the attribute already, which are never given it back or taken off. */
  theirOwn: WeakSet<Element>
}

const HIDDEN: Marking = {
  attribute: 'aria-hidden',
  value: 'true',
  marker: 'data-aria-hidden',
  isSet: value => value !== null && value !== 'false',
  counts: new WeakMap(),
  theirOwn: new WeakSet(),
}

const INERT: Marking = {
  attribute: 'inert',
  value: '',
  marker: 'data-inert-ed',
  // A boolean attribute: any value is inert.
  isSet: value => value !== null,
  counts: new WeakMap(),
  theirOwn: new WeakSet(),
}

/** Counts one more call that hides `element`, and hides it for the first. */
function mark(element: Element, marking: Marking): void {
  const { attribute, counts } = marking
  const count = counts.get(element) ?? 0
  if (count === 0) {
    if (marking.isSet(element.getAttribute(attribute))) marking.theirOwn.add(element)
    else element.setAttribute(attribute, marking.value)
    element.setAttribute(marking.marker, 'true')
  }
  counts.set(element, count + 1)
}

/** Counts one call less, and puts `element` back after the last. */
function unmark(element: Element, { attribute, marker, counts, theirOwn }: Marking): void {
  const count = (counts.get(element) ?? 1) - 1
  counts.set(element, count)
  if (count > 0) return
  if (theirOwn.has(element)) theirOwn.delete(element)
  else element.removeAttribute(attribute)
  element.removeAttribute(marker)
}

function list(targets: Targets): Element[] {
  const all = Array.isArray(targets) ? targets : [targets as Element]
  return all.filter((target): target is Element => target instanceof Element)
}

/**
 * Marks every element in `parent` but the targets, their ancestors and the elements it keeps,
 * as the aria-hidden package does: it walks down from `parent`, and at each level marks the
 * children that hold no target. Calls stack, so an element stays marked until every call that
 * marked it is undone, and an element that had the attribute before keeps it.
 */
function applyToOthers(targets: Element[], parent: Element, marking: Marking): Undo {
  const keep = new Set<Element>()
  const stop = new Set(targets.filter(target => parent.contains(target)))
  for (const target of stop) {
    for (let node: Element | null = target; node && !keep.has(node); node = node.parentElement) {
      keep.add(node)
    }
  }
  const marked: Element[] = []

  const walk = (node: Element) => {
    if (stop.has(node)) return
    for (const child of node.children) {
      if (keep.has(child)) {
        walk(child)
        continue
      }
      mark(child, marking)
      marked.push(child)
    }
  }
  walk(parent)

  let undone = false
  return () => {
    if (undone) return
    undone = true
    for (const node of marked) unmark(node, marking)
  }
}

function start(targets: Targets, options: HideOthersOptions): [Element[], Element] | undefined {
  const elements = list(targets)
  const parent = options.parent ?? elements[0]?.ownerDocument.body
  if (!parent) return undefined
  // Live regions and scripts stay as they are: an announcement outside a dialog is still heard.
  elements.push(...parent.querySelectorAll('[aria-live], script'))
  return [elements, parent]
}

/**
 * Hides everything on the page from assistive technology but the targets, as the aria-hidden
 * package's `hideOthers` (which Radix's modal parts use) does: `aria-hidden="true"` on every
 * element that isn't a target, inside one or above one. Live regions (`aria-live`) stay heard.
 * It returns the function that puts it all back; calls stack, so an element stays hidden until
 * every call that hid it is undone, and one that was hidden already stays hidden.
 *
 *   const undo = hideOthers(dialog)
 *   undo()
 *
 * Hidden elements can still take focus, so trap it inside the targets (`focusScope`), or use
 * `inertOthers`, which a modal dialog does.
 */
export function hideOthers(targets: Targets, options: HideOthersOptions = {}): Undo {
  const started = start(targets, options)
  if (!started) return () => {}
  return applyToOthers(started[0], started[1], HIDDEN)
}

/**
 * Makes everything on the page inert but the targets, as a modal `<dialog>` does to the page
 * behind it (and as the aria-hidden package's `inertOthers`): `inert` on every element that isn't
 * a target, inside one or above one, so nothing else can be focused, clicked or read by
 * assistive technology. Live regions (`aria-live`) are left alone, so a toast outside stays
 * heard and usable. It returns the function that puts it all back; calls stack, as
 * `hideOthers`' do.
 *
 *   const undo = inertOthers([dialog, overlay])
 *   undo()
 */
export function inertOthers(targets: Targets, options: HideOthersOptions = {}): Undo {
  const started = start(targets, options)
  if (!started) return () => {}
  return applyToOthers(started[0], started[1], INERT)
}
