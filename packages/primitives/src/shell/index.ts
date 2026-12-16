/**
 * The logic of an app shell, with no DOM: `ShellMachine` (a Switchyard machine) follows what is
 * open on the page, which set of buttons the rail shows, and the splash. `shellMachine(owner)`
 * starts one for a component. It takes the layout facts from
 * `@ember-joinery/primitives/device-posture`.
 *
 * `ShellHost` is the DOM side: what a shell root owns, and the modifiers that do the work of
 * the machine (`shellRoot`, `railSets`, `railTabs`, `shellSurfaceSync`, `shellCapture`).
 *
 * `ShellStackState` is the drill-down stack of one section, with its modifiers (`shellStack`,
 * `shellStackPage`).
 *
 * `shellReadout` writes one line that says what the rail holds, for a look on a real device.
 */
export * from './machine.ts'
export * from './host.ts'
export * from './stack.ts'
export * from './readout.ts'
