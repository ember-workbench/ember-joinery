const NOT_PROPERTIES = new Set(['offset', 'computedOffset', 'easing', 'composite'])

const kebab = (name: string) => name.replace(/[A-Z]/g, letter => `-${letter.toLowerCase()}`)

/**
 * The CSS properties that animate now in `root` and in what it holds, A–Z: those of each
 * running transition, CSS animation and script animation. A property that changes the layout
 * (`top`, `left`, `width`, `height`) in this list means a layout on each frame.
 */
export function animatedProperties(root: Element): string[] {
  const names = new Set<string>()
  for (const animation of root.getAnimations({ subtree: true })) {
    if (animation instanceof CSSTransition) {
      names.add(animation.transitionProperty)
      continue
    }
    const effect = animation.effect
    if (!(effect instanceof KeyframeEffect)) continue
    for (const frame of effect.getKeyframes()) {
      for (const name of Object.keys(frame)) if (!NOT_PROPERTIES.has(name)) names.add(kebab(name))
    }
  }
  return [...names].sort()
}

/** Waits until each motion in `root` is at its end. A motion that is cancelled is at its end too. */
export async function motionEnd(root: Element): Promise<void> {
  await Promise.allSettled(root.getAnimations({ subtree: true }).map(motion => motion.finished))
}
