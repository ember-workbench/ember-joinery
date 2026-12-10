/**
 * The logic of an app shell, with no DOM: `ShellMachine` (a Switchyard machine) follows what is
 * open on the page, which set of buttons the rail shows, and the splash. `shellMachine(owner)`
 * starts one for a component. It takes the layout facts from
 * `@ember-joinery/primitives/device-posture`.
 *
 * `ShellHost` is the DOM side: what a shell root owns, and the modifiers that do the work of
 * the machine (`shellRoot`, `railSets`, `shellSurfaceSync`, `shellCapture`).
 */
export * from './machine.ts'
export * from './host.ts'
