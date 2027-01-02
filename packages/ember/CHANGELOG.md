# @ember-joinery/ember

## 2.6.1

### Patch Changes

- 4173e31: The rail of the `Sidebar` has `type="button"`. In a `<form>`, a click on the rail no longer sends the
  form. The document of the `RichTextEditor` has `role="textbox"` before the editor starts, so a page
  from the server has the role too.
- @ember-joinery/primitives@2.6.1

## 2.6.0

### Minor Changes

- 5cde341: A new component, `AppLauncher`: the home screen of a set of apps. It has groups of tiles, each with an icon, a name, a description and your own content. The link of an app covers its tile, and it can be a `LinkTo`. An app with a `Title` and no link is one that a person cannot open yet. `AppLauncherHarness` reads it and opens an app.

### Patch Changes

- @ember-joinery/primitives@2.6.0

## 2.5.0

### Patch Changes

- fd47ec7: `CallControls` lists the cameras and microphones again when it gets a new `@stream`. Before, a component that rendered with no stream kept menus with no names, because the browser hides the names until the user allows a device.
- c9fcee8: Kbd's keys meet WCAG AA. A key's text is `--muted-foreground` with a fifth of `--foreground` in it. This gives 4.5:1 or more on `--muted` in every base colour, light and dark. Upstream's colour gave 3.9:1 to 4.5:1 in the light themes. A key in a tooltip keeps the tooltip's colours. If your app has its own rule that darkens the keys, you can remove it.
- 499874c: Fix server rendering and hydration for the parts yielded by Message Scroller.
- 499874c: Keep today's date readable when it appears in an adjacent Power Calendar month.
- fd47ec7: The resize handle of an `Inspector` moves only with a touch, a pen or the main button of a mouse. In the context menu of a `RailGroup`, the up arrow goes to the last row when no row has focus.
- 5ca0417: Sync with upstream: shadcn-ui/ui b37b8de and ember-primitives b054fa9.

  - The style sheets take shadcn's new rules. An input group does not show the focus or error ring of a control in a popover inside it.
  - A disabled menu link item (`LinkItem @disabled`) does not follow its link.
  - The command hotkey ignores a `keydown` event with no `key`, such as the event that autofill sends.
  - A rating's range input goes back to the shown value when the value does not change.
  - The default summary of a display-only rating counts up to `@max` when `@step` is less than 1.

- Updated dependencies [e639a7a]
- Updated dependencies [e639a7a]
- Updated dependencies [e639a7a]
- Updated dependencies [499874c]
- Updated dependencies [e639a7a]
- Updated dependencies [5ca0417]
  - @ember-joinery/primitives@2.5.0

## 2.4.0

### Minor Changes

- fd770a5: `AppShell` is the shell of the device. The outermost one owns a `ShellMachine` and a `devicePosture()` reader, and has two stacks: the content (the page and the surfaces over it) and the rail (the controls). In the installed app on the iPhone Duo, the rail is in the system strip beside the page. On a phone with no strip, the same controls float on the content. On a desktop, they are standard controls in place.

  - `@ember-joinery/ember`: `RailButton`, `RailGroup` (with a context menu, `group.Menu`), `RailTabs` and `RailAction`. `shell.Sheet`, `shell.TakeOver`, `shell.Modal` and `shell.Menu` (also `ShellSheet`, `ShellTakeOver`, `ShellModal`, `ShellMenu`), each opened and closed through the machine. `shell.Splash`, `SHELL_HEAD_SCRIPT` and `SHELL_VIEWPORT`. `<UseShell>`. `AppShell` takes `@ready`, `@railBackdrop` (`none` or `mirror`) and `@railBackdropSource`, and yields `machine`, `posture`, `chrome`, `captureStarted` and `captureStopped`. `@toolbar="auto"` now follows the device posture, not the safe areas.
  - `<ShellMenuItems>` gives the menu's rail set its controls, from any route in the shell. They render after the trigger of the menu, and render nothing when the menu is not a surface of the shell. A control with the same name (or `@key`) in the same place in two sets does not move when the set changes (`data-keep`). The block of a surface also has `hasRailSet`.
  - The context menu of a `RailGroup` (`group.Menu`) is in the document of the shell, not in the top layer. It takes the place of its group: it starts as the group and grows on the spring into its own shape. Its block has `Item` (`@onSelect`, `@variant="destructive"`, `@disabled`) and `Separator` (`RailMenuBlockParams`); it is not a `DropdownMenu`.
  - `<ShellModalItems>` gives the rail set of a modal its controls from in the modal (the steps of a flow); it renders only with the rail in the strip. `RailAction` takes `@push={{false}}` to stay in its place in the order, such as at the top under the menu button. `AppShell` takes `@scrollFade`: the content fades at the top and the bottom of its scroll box (`--jn-shell-scroll-fade`).
  - Open in landscape, the rail is in the strip, and the `Toolbar` block (the menu button) floats at the top left of the page, as in the reference. With no strip, the controls of the page are under an open surface, and a modal floats its own rail set in the modal. The main action is glass.
  - With the rail in the strip and the phone closed, `Sidebar` is the menu surface of the shell, and its trigger stays in place in the rail. `Sidebar` takes `@triggerIcon` and `@triggerLabel` for that trigger: give the `@icon` and the `@label` of your own trigger, and the button keeps its icon, its name and its place when the menu opens. `CameraCapture` in a shell makes room for the larger island while the camera is on.
  - Tokens: `--jn-spring-bouncy`, `--jn-spring-smooth`, `--jn-spring-full`, `--jn-spring-calm`, `--jn-rail-button-size`, `--jn-rail-action-size`, `--jn-rail-gap`, `--jn-shell-edge`, `--jn-shell-rail-mirror-tint`, `--jn-shell-rail-mirror-blur`, `--jn-shell-rail-mirror-saturate`. A `glass` material (`data-material="glass"`).
  - `@ember-joinery/primitives/shell`: `ShellHost` and its modifiers (`shellRoot`, `railSets`, `shellSurfaceSync`, `shellContextMenu`, `shellCapture`), `mirrorContent`, `mirrorMedia`, `mirrorSelector`, `mirrorCrop`, `afterRender`, `later`. `devicePosture()` looks at the window each 400 ms for as long as its owner lives, also reads on `orientationchange`, on a `resize` of the visual viewport and when the document shows again, and ignores a reading while the document is hidden. `@ember-joinery/primitives/device-posture`: `devicePosture()`, `postureOf()`. `@ember-joinery/primitives/dom-context`: `provideAt()`.
  - `@ember-joinery/primitives/system-rail` is deprecated: the safe areas do not describe the strip. The shells do not use it.
  - `@ember-joinery/test-support`: `setupDevicePosture(hooks, POSTURE_INPUTS.x)`, `RailButtonHarness`, `RailActionHarness`, `RailGroupHarness` (with `menu`, the open context menu), `RailTabsHarness`, `ShellSurfaceHarness`, `ShellSplashHarness`, and the chrome, the sets, the mirror and `tap()` on `AppShellHarness` and `ShellToolbarHarness`. `setupSystemRail` is deprecated: it now puts the test on the closed Duo. The harnesses read names and press controls: `controlNames`, `itemNames`, `setControlNames()`, `keptNames` and `press(name)` on `ShellToolbarHarness`; `command(name)`, `run(name)`, `menuItems` and `pick(name)` on `RailGroupHarness`; `buttons` and `press(name)` on `ShellSurfaceHarness`.
  - The shell animates only `transform`, `opacity` and `clip-path`. A surface (`shell.Sheet`, `shell.TakeOver`, `shell.Modal`) has its final box from the start and grows from the circle of its control with `clip-path` (`--jn-from-x`, `--jn-from-y`, `--jn-from-r`, `--jn-to-r`). The context menu of a `RailGroup` has its final box too, and its glass grows with `clip-path`. The shell measures the control at the press, and a new rail set grows with `@starting-style`, so a tap forces no layout.
  - Each surface takes `@forceMount`: it stays rendered while closed (`data-idle`), hidden and inert, so the tap that opens it only changes attributes. `ShellSurfaceHarness.exists` is `false` for a surface at rest.
  - `ShellStack` and `ShellPage`: the drill-down stack of a section. A pushed page moves in from the right and a popped page moves out; the page under the top one keeps its scroll position. While the stack that shows has depth, the rail and the floating controls start with a Back control (`Back to` and the title of the page before) in the place of the menu button, and each page over the root has a Back control over its title. Each section keeps its own stack (`@active`), and a press on the chosen tab of `RailTabs` goes to the root (`@onRoot`). `@ember-joinery/primitives/shell`: `ShellStackState`, `shellStack`, `shellStackPage`, `railTabs`, `shellSurfaceFocus`. The message `shellBackTo`.
  - A touch in the system strip now sends the control `mousedown` and `mouseup` before its click, as a tap does: a tab of the rail is chosen on `mousedown`, so a touch in the strip did not choose it.
  - `RailTabs` has one mark for the chosen tab in the rail and on the content: a circle with the same space to the pill on each side, which moves on the bouncy spring.
  - `@scrollFade` is two gradients over the edges of the content, not a mask on the scroll box. A bar that stays at the top of the content is over the fade with `z-index: 2` or more. On a touch device the scroll bar of the content does not show.
  - The mirror of the rail makes no new copy for a change of an attribute that follows focus, hover or a press, and waits while the shell moves. The mirror of a video draws 30 frames each second at most, and none while the video does not show.
  - `@ember-joinery/test-support`: `ShellStackHarness`, `ShellPageHarness`; `backControl`, `back()` and `animatedProperties` on `ShellToolbarHarness`; `pill`, `mark`, `moved()` and `animatedProperties` on `RailTabsHarness`; `origin` and `animatedProperties` on `ShellSurfaceHarness`; `scrollFade` and `animatedProperties` on `AppShellHarness`.
  - One press motion for each control of the shells and of `CameraCapture` and `CameraControls`, in the rail, on the content and in place: `--jn-press-scale` and `--jn-press-time`. The control stays down for the whole time of the press, also after a fast tap, and a control whose rail set goes with the same tap shows until its press is done. The shell keeps the circle and the colour of the pressed control for 3 seconds, so a surface that the app opens a moment later grows from it, also when the control is gone.
  - A touch in the strip finds a row of an open context menu.
  - `ShellReadout` is a debug line for a real device: in the content of an `AppShell`, it shows the posture, the surface on top, `innerWidth` and `outerWidth`, and for each rail set its name, whether it is on, the number of its buttons, the place of the first one, and its visibility and opacity. It reads them again each 500 ms. `@ember-joinery/primitives/shell`: `shellReadout`, `railReadout`. `@ember-joinery/test-support`: `ShellReadoutHarness` (`line`), and `stripFaults` on `ShellToolbarHarness`: the name of each control of the set that shows which is not in the strip, or is not the top element at its middle.
  - A tab of `RailTabs` takes `@locked`: it is dim (`--jn-rail-tab-locked-opacity`, 0.32) and has `aria-disabled`, and a press, a touch in the strip, Enter and Space do not change the value. `RailTabs` takes `@onLocked(value)`, so the app can tell the user why. `RailTabsHarness` has `locked`.
  - The `close` of the block of a surface gives a promise. It resolves when the exit motion of the surface and of its rail set is done. When a route owns a surface, close it first and then change the route: a route change removes the surface and its controls in one frame. `ShellHost` has `atRest()` for the same wait (1 second at most).
  - The motion of a rail set is new. A button, a group and the tabs scale from 0.86 and fade, from their own centre. The main action only fades. The old set goes in 180 ms; the new set comes in 260 ms, 60 ms after the tap, with no stagger. Tokens: `--jn-rail-set-out`, `--jn-rail-set-in`, `--jn-rail-set-wait`, `--jn-rail-set-scale`, `--jn-rail-set-reduced` (the plain fade of reduced motion, 120 ms). `--jn-rail-wait` is gone. `AppShell` takes `@motion` (`auto`, `reduced` or `none`): with `none`, a rail set changes in one frame, a press has no spring, and the surfaces have the plain fade. `ShellHost` has `motion`, and `AppShellHarness` has `motion`.
  - `ShellList`: a list in groups (`list.Group` with `@title` and `@count`, `group.Row`, `group.Text`). The header of a group sticks at the top of the box that scrolls. The list is as wide as the page and no more: a long name is cut with an ellipsis. With floating controls, the header keeps clear of the safe area and of the floating menu button. `ShellListHarness` (`titles`, `headers`, `rowNames`, `cutRows`, `press(name)`).
  - `ShellSplit`: a list and a detail side by side on the open iPhone Duo in landscape (`split.List`, `split.Detail`, `isSplit`). Each side scrolls in its own box. A `ShellPage` in a side does not move in or out, and the rail has no Back control while the sides show. `AppShell` yields `isSplit`, and `ShellHost` has `isSplit`. `ShellSplitHarness` (`isSplit`, `list`, `detail`).
  - Open in landscape, the floating menu button does not show while a `Sidebar` with a trigger of its own is open, so it does not cover the sidebar.
  - With no strip, the floating controls have `z-index: 9` (it was 3): a bar of the page that stays at the top, with `z-index: 8` or less, does not take their touch. The menu button that floats on the page open in landscape has the same level. `floatingFaults` on `ShellToolbarHarness` names each floating control that is not the top element at its middle.
  - `POSTURE_INPUTS.phoneInstalled`: a phone with no strip, as the installed app (390 × 844). `setControls()` and `backControl` of `ShellToolbarHarness` leave out a control that does not show.
  - `AppShell` yields `railOffset`: the safe offset of the rail in the strip, `{ top, bottom }` in CSS pixels. `top` has the room for the larger island while the app captures (`captureStarted`). Each is 0 with no strip. `ShellHost` has the same getter, and the shell has the values in CSS as `--jn-rail-top` and `--jn-rail-bottom`.
  - `@ember-joinery/test-support`: `setDefaultDevicePosture(input)` sets the posture of each test that sets none, and of `set(undefined)`. A browser with no mouse (a CI runner) is a phone, so a test app calls it with `POSTURE_INPUTS.desktop` before the tests start.

- fd770a5: Shells get a toolbar rail for the iPhone Duo outer screen. `AppShell`, `WindowFrame` (with `@fill`), `SplitView` and `Inspector` take `@toolbar` (`auto`, `on` or `off`) and yield `Toolbar` and `hasToolbar`. On a screen with a system rail, the outermost shell that asks for a rail renders it at the physical right, also in a right-to-left page. Without a rail, each shell's layout does not change. In a server-side render, there is no rail and the items render in place. `<ShellToolbarItems>` puts a page's main actions in the rail, or in place when there is no rail. The guide's shells use it.

  - `@ember-joinery/primitives/system-rail`: `systemRail()` and `isRailInset()`. The rail is the safe area at the right that Safari gives on the Duo, in portrait and in landscape.
  - `@ember-joinery/primitives/dom-context`: `provided(node, key)` reads a provider's data from code. `<Provide>` renders its block without a node in a server-side render, which has no `document`.
  - `@ember-joinery/test-support`: `ShellToolbarHarness`, `setupSystemRail(hooks)`, and `hasShellToolbar` and `shellToolbar` on the four shell harnesses.
  - A fullscreen `AppShell` gives `<html>` its background and no overscroll bounce.
  - Each `SplitView` column scroller is now in the tab order (`tabindex="0"`), so the keyboard can scroll a column that holds only text. It shows a focus ring.

### Patch Changes

- Updated dependencies [fd770a5]
- Updated dependencies [fd770a5]
  - @ember-joinery/primitives@2.4.0

## 2.3.0

### Minor Changes

- 89e582f: New: Joinery's CSS sets out Formwright's `f.List` (`@ember-formwright/ember` 4.2 and later) in
  shadcn's look. The list is a FieldSet, and its legend is a FieldLegend, in each style. Each item
  is a row of Fields. Its buttons come after the Fields, in line with the controls, also when a
  Field shows an error. In a list narrower than 24rem, the Fields stack and the buttons go under
  them. Put `{{asButton}}` on the buttons to make them Joinery Buttons. Without it, they look like
  the outline Button of the style. The tests and the guide use Formwright 4.2.

### Patch Changes

- 72655c4: Fix: a part that acts on a click shows the pointer cursor. This applies to a button, a link, a
  tab, a toggle, a checkbox, a switch, a select and a summary. Before, these parts showed the
  arrow, because Tailwind 4's preflight and the browser give a button the arrow. A disabled part
  keeps the arrow, and a style's own cursor (for example `cursor-grab`) still wins.
- @ember-joinery/primitives@2.3.0

## 2.2.0

### Minor Changes

- 9d7f1d9: `<CodeBlock @variants>` shows one example in named variants, such as stock Ember and Veneer. A
  toggle (a Joinery `ToggleGroup`) selects the variant. The block shows the note and the code of
  the chosen variant, and its copy button copies that code. `localStorage` keeps the choice under
  `CODE_VARIANT_KEY` (`workbench:code-variant`). Thus all blocks on the page switch together, and a
  choice in another tab switches them too. Without a saved choice, the block shows the first
  variant. `@variantsLabel` gives the toggle its accessible name (default "Code variant").

  `CodeBlockHarness` gets `variantToggle`, `variantNames`, `variantLabels`, `selectedVariant`,
  `variantNote`, `variantToggleLabel` and `selectVariant()`. `joinery.css` styles the note and the
  toggle (`jn-code-block-note`, `jn-code-block-variants`).

### Patch Changes

- Updated dependencies [e5e925a]
  - @ember-joinery/primitives@2.2.0

## 2.1.0

### Minor Changes

- bd67b62: New: `CallControls`, the controls of a video call. Its camera and microphone toggles
  (`aria-pressed`) set `track.enabled` on the tracks of `@stream`. Its menus list the devices
  from `enumerateDevices`, and report a choice to `@onDeviceChange`. "Leave" calls `@onLeave`.
  It does no networking. Its buttons are a WAI-ARIA toolbar.

  `CameraCapture` records video: "Record" and "Stop recording" give `@onRecord` a `Blob` from
  `MediaRecorder`. The button shows only where the browser has `MediaRecorder`. `@audio` asks
  for the microphone too.

  New in `@ember-joinery/primitives/capture`: `listDevices(mediaDevices, kind?)`. `settled()` now
  waits for a recording to be reported.

  New in `@ember-joinery/test-support`: `CallControlsHarness`. `CameraCaptureHarness` gets
  `record()`, `stopRecording()` and `isRecording`. `setupFakeCamera` lists a fake microphone too,
  and gives an audio track when `getUserMedia` asks for `audio`.

- bd67b62: New: `CameraCapture`, a device camera with a preview and a photo. It asks for the camera only
  when the user presses "Start camera". It switches between cameras, and shows zoom and a light
  only when the camera reports them. When the camera is blocked or missing, it tells the user what
  to do, and offers "Choose a file" (`@onFile`). Its controls are a WAI-ARIA toolbar.

  New in `@ember-joinery/primitives/capture`: `CaptureMachine` (`captureMachine(owner, host)`), a
  Switchyard chart with the states `idle`, `requesting`, `live`, `recording`, `captured`,
  `denied` and `no-device`; `photoOf(video)`; and the `srcObject` modifier.

  New in `@ember-joinery/test-support`: `CameraCaptureHarness`, and `setupFakeCamera(hooks,
options)`, which gives headless Chrome a camera from a canvas's `captureStream()`.

- bd67b62: Add `CameraControls`, the controls of a 3D camera that orbits a target: drag, wheel, pinch,
  keys, toolbar buttons and preset views, with the state as text for screen readers and no 3D
  dependency. Add its `CameraControlsHarness`.

  The toolbar of `CameraControls` is a WAI-ARIA toolbar: one tab stop, and the arrow keys move between
  the buttons. A button at a limit is `aria-disabled`, so it keeps its focus.

- bd67b62: Add `ImageEditor`, which crops (free or to a ratio), rotates, flips, draws, adds arrows and text,
  and changes brightness and contrast, with undo and redo. Save gives the edited image as a
  `Blob`. Each drag has a way with single clicks: number fields, arrow keys, and "Add" buttons.
  Add `ImageEditorHarness`. Add the `@ember-joinery/primitives/image-edit` primitive: the edits as
  plain data (`ImageEdit` and its functions), an undo history (`EditHistory`), and
  `renderImageEdit()`, which encodes an edit as a `Blob`.
- bd67b62: Add `PanZoom`, a view that pans and zooms its content by drag, wheel, pinch, keys and toolbar
  buttons, and its `PanZoomHarness`. Add the `@ember-joinery/primitives/gesture` primitive: the
  `GestureMachine` (a Switchyard chart), the `gesture` modifier, and the `Camera2D` and `Camera3D`
  types with their clamp helpers.

  The toolbar of `PanZoom` is a WAI-ARIA toolbar: one tab stop, and the arrow keys move between
  the buttons. A button at a limit is `aria-disabled`, so it keeps its focus.

- bd67b62: Add `@ember-joinery/scene`, an opt-in add-on: `<Scene>` draws a Three.js scene with a
  `PerspectiveCamera` that follows the `Camera3D` state of `CameraControls`. With no WebGL, it
  shows a translated fallback, and the controls stay. It exports `applyCamera`, `fitCamera` and
  `hasWebGL`, and `SceneHarness` from `/test-support`. `three` is a peer dependency.

### Patch Changes

- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
  - @ember-joinery/primitives@2.1.0

## 2.0.0

### Minor Changes

- 50c23df: Add the template form of the data table. Give the rows as `@data`, and declare the columns in
  the block with `<t.Column>` and `<t.SelectionColumn>`. The data table makes its TanStack table
  from the declarations, and renders it with Joinery's Table. A `<:cell>` or `<:header>` block
  gives the content of a column, and a `@sortable` column keeps its sort button and `aria-sort`.
  `@format`, `@align`, `@size`, `@filter`, `@hideable`, `@initialState`, `@state`,
  `@onStateChange`, `@getRowId` and `@features` configure the table, and `defaultFeatures` is the
  feature set of upstream's demo. The `<:toolbar>`, `<:footer>`, `<:empty>` and `<:bodyEnd>`
  blocks hold the parts around the table. `@table` with `createTable()` stays the upstream shape.
  `@ember-joinery/ember` adds the styles of the parts that the data table renders.

  `DataTableHarness` gets `scrollToEnd()`. It scrolls the last row into view, and again while more
  rows come in, so a test can drive a sentinel in `<:bodyEnd>` that loads the next page.

- 50c23df: The `radio`, `checkbox-group`, `combobox` and `native-select` controls take a block for the
  content of each option, as the `select` and `toggle-group` controls do. A radio group or a
  checkbox group gives the block `option.Title` and `option.Description`, then the option:
  `<field.Control @variant="card" as |option plan|><option.Title>{{plan.name}}</option.Title>`.
  A combobox gives the block the option, for each item. A native select gives it the option, for
  the text of each `<option>`. `@options` stays the data. Without a block, the accessors write
  each option as before.

  The harnesses read both forms: `optionLabel(key)` and `optionDescription(key)` on
  `RadioGroupFieldHarness` and `CheckboxGroupFieldHarness`, `itemTexts` on
  `ComboboxFieldHarness`, and `text` and `optionText(key)` on `NativeSelectFieldHarness`.

- 50c23df: The items of a `Questionnaire` register themselves. Without `@items`, the questionnaire reads
  each `q.Item` (its name, `@required` and `@disabled`) and each `i.Choice` (its value and
  `@disabled`) from its block, in template order. Progress, the actions and the shortcuts are
  right from the first render, as with `@items`. `@items` stays, and it is the source when you give
  it. In a server render, give `@items`: the items cannot declare themselves without a `document`.
- 50c23df: `RichTextEditor` yields `e.Toolbar` and `e.editor`. The block of `e.Toolbar` gives the tools as
  parts, in template order: `tb.BlockType`, `tb.Bold`, `tb.Italic`, `tb.Underline`, `tb.Strike`,
  `tb.Code`, `tb.BulletList`, `tb.OrderedList`, `tb.Blockquote`, `tb.CodeBlock`, `tb.Undo` and
  `tb.Redo`, with `tb.Group` and `tb.Separator`. A button of the app between two tools joins the
  tab stop and the arrow keys of the toolbar. `@toolbar` stays for the default toolbar, which now
  renders the same parts. A group of the default toolbar is now a `group` element with
  `data-slot="rich-text-editor-group"`, in place of a Toggle Group. Its toggles keep the look of
  Toggle Group items. The groups now have a gap of one step, so undo and redo are one step apart.

  `RovingFocus` (`@ember-joinery/primitives/roving-focus`) gets `adopt(element)`, which makes an
  element an item without the `item` modifier, and `isItem(element)`.

- 23d3bca: Split View and Inspector get a second breakpoint, so an app can have three layouts: one column,
  two panes and the full layout. Each takes `@expandedBreakpoint`, yields `layout` (`compact`,
  `medium` or `expanded`) and sets `data-layout`. Each calls `@onLayoutChange` with its first
  layout, then with each new layout. By default, `@expandedBreakpoint` is `@compactBreakpoint`, so
  a component has no medium layout and does not change.

  - Split View: a medium view is too narrow for its columns side by side, so the sidebar shows as
    `@mode` says. `@compactMode="overlay"` keeps the sidebar out of the stack of a compact view:
    the view shows the detail, and `SidebarToggle` shows the sidebar over it as a menu. Each new
    layout starts the columns at their default widths. The detail stays in the page, so it keeps
    its scroll position and its focus.
  - Split View: a sidebar over the detail now gives its text `--foreground`, the colour of its
    `--background`. Before, its text had the colour of the page around it.
  - Inspector: a medium inspector shows the pane in a sheet from the inline end. A compact one
    shows it from `@compactSide`, as before. The two sheets share one open state.

  `SplitViewHarness` gets `layout` and `compactMode`. `InspectorHarness` gets `layout` and
  `isSheet`.

### Patch Changes

- 23d3bca: A destructive Alert's description now has the full `--destructive` colour, in every style and
  base colour. Before, it had upstream's 90% of `--destructive`, which is 4.49:1 on `--card` in
  the light themes. That is less than the 4.5:1 that WCAG AA asks of small text. The full colour
  is 4.76:1 in the light themes, and 5.86:1 to 6.2:1 in the dark themes.

  This is a deviation from shadcn/ui. To get upstream's colour back, set it in your own CSS. It
  does not meet WCAG AA.

  ```css
  [data-slot='alert'][data-variant='destructive'] > [data-slot='alert-description'] {
    color: color-mix(in oklab, var(--destructive) 90%, transparent);
  }
  ```

- 23d3bca: The days of a Calendar no longer read their day when an event comes. Other code can move focus
  off a day while Ember records what that code reads. An example is the modifier of an inline
  Formwright 4 field, which focuses its control after each change. Before, the blur listener of
  the day read the day there. That code then ran again at each render of the calendar. On Ember
  6.12, the next render asserted "You attempted to update `undefined`, but it had already been
  used previously in the same computation".

  `CalendarState` gets `dayEvents`, a modifier for the button of each day:
  `{{this.state.dayEvents day}}`. It calls `clickDay`, `focusDay`, `blurDay` and `keyDay` with
  the day that the modifier got. The styled and the headless Calendar use it in place of
  `{{on "click" (fn this.state.clickDay day)}}` and the three other listeners. Markup of your own
  that uses `CalendarState` can use it too.

- 26f54c4: The homepage and the docs links are now on https://ember-workbench.dev/.
- Updated dependencies [23d3bca]
- Updated dependencies [26f54c4]
- Updated dependencies [23d3bca]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
  - @ember-joinery/primitives@2.0.0

## 1.1.0

### Minor Changes

- 9728270: `AppShell`: the frame of an app. It yields a header, a sidebar, the content, an aside and a
  footer, each a landmark, and starts with a link that skips to the content. `@layout="alt"` runs
  the sidebar the full height, and `@fullscreen` makes only the content scroll, below bars that
  are materials. `AppShellHarness` drives it.
- 9728270: Inspector is a new component: a pane after the content it inspects, as SwiftUI's `.inspector()`. A narrow inspector shows the pane in a sheet. `InspectorHarness` drives it.
- 9728270: Materials: a surface that shows the page behind it. Add the `jn-material` class to a bar or a
  pane and pick a thickness (`ultrathin`, `thin`, `regular`, `thick`) or a surface (`bar`,
  `sidebar`, `sheet`, `popover`, `hud`) with `data-material`. A material is opaque until the app
  sets `data-jn-material="glass"` on its root. It is opaque again for a user who asks for less
  transparency or more contrast, and no fill is below the opacity that keeps the theme's text at
  WCAG AA. `joinery.css` also sets the safe-area tokens (`--jn-safe-top` and the rest) and the
  title bar tokens of an installed desktop app.
- 9728270: `NavigationBar` is new: the bar at the top of a screen on a phone, with `Leading`, `Title` and `Trailing` parts and a large title (`NavigationBarLargeTitle`) that scrolls under the bar. `NavigationBarHarness` drives it.
- 9728270: `NavigationStack` is new: push and pop navigation where the nested routes are the stack, with a back button, a view transition for each change of depth, and an edge swipe that goes back in an installed app. `NavigationStackHarness` drives it.
- 9728270: `Page`: one screen of an app. Its header has a nav, a title, a description, actions and a
  footer row for tabs, over a body. `@variant="settings"` keeps the body in a readable column,
  and a sticky header is a material. `PageHarness` drives it.
- 9728270: A new component, `PullToRefresh`: it wraps scrolling content and calls `@onRefresh` when a touch or a pen pulls the content down from the top. It yields `refresh` and `isRefreshing` for a button, and a live region announces the refresh. `PullToRefreshHarness` drives it.
- 9728270: SplitView is a new component: two or three resizable columns (a sidebar, an optional content list and a detail), as SwiftUI's `NavigationSplitView`. A narrow view shows one column at a time. `SplitViewHarness` drives it.
- 9728270: A new component, `StatusBar`: the bar at the bottom of a window, with `Leading`, `Center`, `Trailing` and `Item` parts. `Item @live={{true}}` is a polite live region. `StatusBarHarness` reads it.
- 9728270: A new component, `TabBar`: the tab bar of a phone or tablet app, a `<nav>` of links with `aria-current="page"` on the current one. It has a `bar` and a `floating` variant, a `top` placement, badges, a `Search` part, an `Accessory` part, and `@minimizeOnScroll`. `TabBarHarness` drives it.
- 9728270: A new component, `TitleBar`: the bar at the top of a window, after the macOS window toolbar. It has `unified`, `unified-compact` and `expanded` variants, `Leading`, `Title`, `Center`, `Trailing`, `Toolbar` and `TrafficLights` parts, a drag region (`app-region`), room for the native window controls (`@controls="start"` or `"overlay"`), and an inactive look while the window has no focus. `TitleBarHarness` reads it.
- 9728270: `Toolbar`: the WAI-ARIA toolbar. Its controls share one tab stop and the arrow keys move
  between them. It has groups, a separator, a spacer, and `Leading`, `Center` and `Trailing`
  thirds for a window's toolbar. `ToolbarHarness` drives it.
- 9728270: A new component, `WindowFrame`: a frame that looks and behaves as a desktop window, with `TitleBar`, `Sidebar`, `Body` and `StatusBar` regions. It has `window`, `settings`, `panel` and `hud` variants, `@fill` for the root of an Electron, Tauri or installed PWA app, and `@fullHeightSidebar`. `WindowFrameHarness` reads it.

### Patch Changes

- Updated dependencies [9728270]
  - @ember-joinery/primitives@1.1.0

## 1.0.1

### Patch Changes

- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
  - @ember-joinery/primitives@1.0.1

## 1.0.0

### Major Changes

- a73065d: The first release of Joinery's core packages: `@ember-joinery/primitives` (headless behaviour
  and utilities), `@ember-joinery/ember` (the styled components and their compiled CSS) and
  `@ember-joinery/test-support` (a harness for each of them).

### Minor Changes

- a73065d: `Accordion` is shadcn's Accordion, and `@ember-joinery/primitives/accordion` the headless one
  under it, Radix's, covering ember-primitives' too: `@type="single"` (optionally `@collapsible`) or
  `"multiple"`, controlled (`@value`, `@onValueChange`) or not (`@defaultValue`), disabled items or
  a disabled accordion, each item a heading with a trigger (`aria-expanded`, `aria-controls`) and a
  content region labelled by it, and the arrow keys, Home and End between triggers, by
  `@orientation` and direction. The styled trigger draws upstream's chevrons (`@icon` and
  `@openIcon` replace them), and the content animates from its measured height.
  `AccordionState` and `AccordionItemState` hold the behaviour for components built on it.
  `@ember-joinery/test-support` adds `AccordionHarness`.
- a73065d: `AlertDialog` is shadcn's Alert Dialog: Trigger, Content (`@size`: `default` or `sm`), Header,
  Footer, Media, Title, Description, and Action and Cancel Buttons; Cancel has focus when it
  opens, and a press outside doesn't close it. `@ember-joinery/test-support` adds
  `AlertDialogHarness`.
- a73065d: `Alert` is shadcn's callout, with the `alert` role and a typed `@variant` (`default` or
  `destructive`). It yields its parts, `Title`, `Description` and `Action`, each taking `@as`,
  and a modifier for each (`<h3 {{a.title}}>`) to make your own element that part.
  `@ember-joinery/test-support` adds `AlertHarness`.
- a73065d: `@ember-joinery/primitives/aspect-ratio` is Radix's AspectRatio: content held to `@ratio`,
  with only the styles that hold it, set through the CSSOM. `AspectRatio` in
  `@ember-joinery/ember` is shadcn's, on it. `@ember-joinery/test-support` adds
  `AspectRatioHarness`.
- a73065d: `Attachment` is shadcn's Attachment: a file or image in a chat composer, a message thread or an
  upload list, with `@state` (`idle`, `uploading`, `processing`, `error`, `done`), `@size`
  (`default`, `sm`, `xs`), `@orientation` (`horizontal`, `vertical`), `@as`, and its parts,
  yielded as components and modifiers (`Media` with `@variant`, `Content`, `Title`,
  `Description`, `Actions`, `Action`, a ghost `icon-xs` Button by default, and `Trigger`, a button
  or link over the whole card below the actions). `AttachmentGroup` lays attachments out in a row
  that scrolls across and snaps. `@ember-joinery/test-support` adds `AttachmentHarness` and
  `AttachmentGroupHarness`.
- a73065d: `Avatar` is shadcn's Avatar, with `@size` and its `Image`, `Fallback` and `Badge` parts, and
  `AvatarGroup` with its `Count`. It is built on `@ember-joinery/primitives/avatar`, ember-primitives'
  and Radix's headless Avatar: the image renders once it has loaded, the fallback shows until
  then (after `@delayMs`) and if it fails, the URL goes on the image or the avatar, and the
  avatar yields where its image is; `ImageLoader` loads an image off the page, and tests wait for
  it. `@ember-joinery/test-support` adds `AvatarHarness` and `AvatarGroupHarness`.
- a73065d: `Badge` is shadcn's Badge, with a typed `@variant` (`default`, `secondary`, `destructive`,
  `outline`, `ghost` or `link`), `@as` for another tag, and an `asBadge` modifier for your own
  elements and components (`<LinkTo {{asBadge}}>`); `badgeClasses()` and `badgeAttributes()`
  return what both render. `@ember-joinery/test-support` adds `BadgeHarness`.
- a73065d: `@ember-joinery/primitives/breadcrumb` is ember-primitives' Breadcrumb: a named `nav` around an
  ordered list, yielding a `Separator` that assistive technology skips
  (`breadcrumbSeparatorAria()`). `Breadcrumb` in `@ember-joinery/ember` is shadcn's, yielding
  `List`, `Item`, `Link`, `Page`, `Separator` (lucide's chevron, mirrored right to left, or your
  block or `@icon`) and `Ellipsis`, each also a modifier (`<LinkTo {{b.link}}>`).
  `@ember-joinery/test-support` adds `BreadcrumbHarness`, which drives both.
- a73065d: `Bubble` is shadcn's Bubble: a message's surface, with its seven `@variant`s, `@align`, `@as`,
  and its parts, yielded as components and modifiers: `Content` (`@as="button"` or `"a"`, or the
  `content` modifier on a `LinkTo`, makes the bubble a button or a link) and `Reactions`
  (`@side`, `@align`). `BubbleGroup` stacks consecutive bubbles from one sender.
  `@ember-joinery/test-support` adds `BubbleHarness` and `BubbleGroupHarness`.
- a73065d: A Dropdown Menu's, Popover's, Select's, Tooltip's or other overlay's trigger, and a Combobox's
  input, joins a `ButtonGroup` as upstream's does: `button-group.css` restates the group's rules (joined corners,
  one border between parts, the last part's rounded end, a select trigger's `w-fit`, a focused
  part's raised `z-index`) one overlay root down, since Joinery's overlay roots are elements with
  `display: contents` where Radix's (and Base UI's Combobox) render none. Likewise an `InputGroup` addon that is an
  overlay's trigger narrows the input's padding beside it, as an addon of its own does.
- a73065d: `ButtonGroup` is shadcn's Button Group: buttons joined into one control, in a row or a column
  (`@orientation`), with its `Separator` (its ARIA the primitives' `separatorAria()`) and `Text`
  parts; `buttonGroupClasses()` returns what it renders. `@ember-joinery/test-support` adds `ButtonGroupHarness`.
- a73065d: `Button` is shadcn's Button, with typed `@variant` and `@size`, `@as` for another tag, and a
  `asButton` modifier for your own elements and components (`<LinkTo {{asButton}}>`);
  `buttonClasses()` and `buttonAttributes()` return what both render. `@ember-joinery/test-support`
  adds `ButtonHarness`.
- a73065d: `Calendar` is shadcn's Calendar, with Joinery's own date picking in place of React DayPicker
  and no date library: `@mode` `single`, `multiple` or `range` (`@value`, `@defaultValue` and
  `@onValueChange`, a `Date`, `Date[]` or `{ from, to }`), month and year dropdowns
  (`@captionLayout`), several months, `@disabled`, `@hidden` and `@modifiers` matchers, week
  numbers, outside days, fixed weeks, and the date grid's keys, right to left too. Names,
  numbers and the week's first day come from Intl in `@locale`; `@calendar` and `@numerals` show
  any calendar Intl knows, such as the Persian one. A `<:day>` block draws what each day shows.
  `@ember-joinery/primitives/calendar` is the headless one, with `CalendarState` and its date
  helpers, and `@ember-joinery/test-support` adds `CalendarHarness`.
- a73065d: `Card` is shadcn's card, with `@size` (`default` or `sm`) and the `--card-spacing` variable for
  its spacing. It yields its parts, `Header`, `Title`, `Description`, `Action`, `Content` and
  `Footer`, each taking `@as`, and a modifier for each (`<LinkTo {{c.title}}>`).
  `@ember-joinery/test-support` adds `CardHarness`.
- a73065d: `@ember-joinery/carousel` is a new add-on: shadcn's Carousel, on Embla's framework-agnostic
  `embla-carousel`. `Carousel` takes upstream's `@orientation`, `@opts`, `@plugins` and `@setApi`,
  and yields `Content`, `Item`, `Previous` and `Next` (with `item`, `previous` and `next`
  modifiers) and what upstream's `useCarousel()` returns: `api`, `canScrollPrev`, `canScrollNext`,
  `scrollPrev`, `scrollNext`, `scrollTo` and `orientation`. It takes its direction from the
  nearest `dir` and follows it, flips the arrow keys right to left, takes the up and down arrows
  when vertical, names each slide by its place (`@slideLabel`), and reinitializes in place when
  its options or plugins change. `{{embla}}` is its headless part, for markup of your own. Its
  `/test-support` has `CarouselHarness`, and `settled()` waits for a carousel to come to rest.
  `@ember-joinery/ember`'s style sheets style its parts.
- a73065d: `@ember-joinery/chart` is a new add-on: shadcn's charts, drawn as declarative Glimmer SVG on
  `d3-scale` and `d3-shape` with an API shaped like recharts. `ChartContainer` takes the chart's
  `@config` (labels, icons and colours, set as `--color-<key>` variables, light and dark) and the
  `@initialDimension` it draws at before it is measured, and yields `AreaChart`, `BarChart` and `LineChart`, which yield recharts' parts: `XAxis`, `YAxis`,
  `CartesianGrid`, `Area`, `Bar` and `Line` (each with `LabelList`), `ChartTooltip` and
  `ChartLegend`. The geometry is recharts 3's (margins, nice ticks, overlapping labels dropped,
  stacking, bar bands, curves), so a chart draws the paths recharts draws, with recharts' class
  names. `ChartTooltipContent` and `ChartLegendContent` are shadcn's; the tooltip follows the
  pointer and, with the accessibility layer, the arrow keys, and its `@formatter` is a function
  that returns an entry's text or a component that draws the entry (recharts' formatter can
  return markup). `Dot` and `ChartStyle` go with them. Its `/test-support` has `ChartHarness`,
  `ChartTooltipHarness` and `ChartLegendHarness`. `@ember-joinery/ember`'s CSS styles the chart,
  its tooltip and its legend. The built modules that hold code ported from recharts keep
  recharts' MIT notice.
- a73065d: `Checkbox` is shadcn's Checkbox, on Radix's: `@checked`, `@defaultChecked` and
  `@onCheckedChange` (controlled or not), the `'indeterminate'` state (`aria-checked="mixed"`),
  `@disabled`, `@required`, and `@icon` and `@indeterminateIcon` to replace its marks. In a form, a
  hidden native checkbox beside it submits its `name` and `value`, and a reset restores it.
  `@ember-joinery/primitives/checkbox` is the headless one, with its `Indicator`, and
  `@ember-joinery/test-support` adds `CheckboxHarness`.
- a73065d: `@ember-joinery/code-block` is a new add-on: shadcn's Code Block, for code, terminal output and
  diffs. `CodeBlock` yields a header, title, actions, a copy button, the content and its lines,
  with line numbers (from any `@startLine`), wrapping, highlighted and diff lines, a `sm` size and a
  `destructive` variant. `highlightedCode` highlights with Shiki's JavaScript engine, loading Shiki
  and each language on first use, tokenizing only the new lines as code streams in, and rendering
  ANSI colours; `highlightCode`, `registerLanguage` and `configureHighlighter` go with it. Its
  `/test-support` has `CodeBlockHarness` and `setupClipboard()`. `@ember-joinery/ember`'s style
  sheets style its parts.
- a73065d: `Collapsible` is shadcn's Collapsible, and `@ember-joinery/primitives/collapsible` the headless
  one under it, Radix's: a trigger (`aria-expanded`, `aria-controls`) that shows and hides content,
  controlled (`@open`, `@onOpenChange`) or not (`@defaultOpen`), with a yielded `trigger` modifier
  for your own element (`<Button {{c.trigger}}>`). The content stays in the document, `hidden`
  while closed, animates out through `Presence`, and is measured into
  `--radix-collapsible-content-height` and `-width`; `CollapsibleState` holds the behaviour for
  components built on it. Joinery's base keeps a part that is `hidden` hidden whatever `display`
  a class gives it, as Tailwind's preflight does, so content laid out with `flex` stays out of the
  way while closed. `Presence` now also yields `isExiting`. `@ember-joinery/test-support` adds
  `CollapsibleHarness`.
- a73065d: `Combobox` is shadcn's Combobox, on Base UI's: `<Combobox @items={{…}} as |c|>` yields Input
  (in its input group, with `@showTrigger`, `@showClear`, `@groupClass` for the group, and
  an `Addon` it yields for an icon beside the input),
  Trigger, TriggerIcon, Clear, Value, Content, List, Item, Group, Label, Collection, Empty,
  Separator, Chips, Chip and ChipsInput. Typing filters `@items` (an `Intl.Collator` match anywhere in the label, or your
  own `@filter`, or `@filter={{null}}` for results filtered elsewhere) and the arrow keys
  highlight an item while focus stays in the input; `@multiple` shows the chosen items as chips,
  `@autoHighlight` highlights the first match, and the input can sit inside the popup behind a
  trigger of your own. `@ember-joinery/primitives/combobox` is the headless one, and
  `@ember-joinery/test-support` adds `ComboboxHarness`.
- a73065d: `Command` is shadcn's Command, on the headless one: Input (in upstream's input group, with its
  search icon, `@searchIcon`), List, Empty, Group, Item (with its check, `@checkIcon`), Separator
  and Shortcut. `CommandDialog` is shadcn's: a Command in Joinery's Dialog, its title and
  description visually hidden, with no close button unless `@showCloseButton`, and `@hotkey`.
- a73065d: `ContextMenu` is shadcn's Context Menu, on Radix's: a right click on `<c.Trigger>` (or a long
  press by touch or pen) opens its content at the pointer, in place of the browser's own menu. Its
  content, items, checkbox and radio items, labels, separators, shortcuts and submenus are the
  Dropdown Menu's, with `context-menu` in their classes and slots, and `{{c.trigger}}` makes your
  own element the trigger, styled as `<c.Trigger>` is. `@onOpenChange` tells you when
  it opens and closes. `@ember-joinery/primitives/context-menu` is the headless one, and
  `@ember-joinery/test-support` adds `ContextMenuHarness`, with `open(point)` for a right click and
  `longPress()`.
- a73065d: `Dialog` is shadcn's Dialog: Trigger, Content (with its overlay and a close button,
  `@showCloseButton`, `@closeLabel` and `@closeIcon`), Header, Footer (`@showCloseButton`), Title,
  Description and Close, with the `trigger` and `close` modifiers for your own elements.
  `@ember-joinery/test-support` adds `DialogHarness`, which follows the content into the top layer.
- a73065d: `DirectionProvider`, `getDirection` and `isRTL` come from `@ember-joinery/ember` too, as shadcn's
  Direction (`useDirection` is `getDirection(element)`): the same as the primitives'.
- a73065d: `Drawer` is shadcn's Drawer, on the headless one in `@ember-joinery/primitives/drawer`: a panel
  from any edge of the screen (`@direction`), with upstream's handle, header, footer, title and
  description, and vaul's snap points, nested drawers and scaled background. `joinery.css` (and
  every style) ships vaul 1.1.2's CSS, which slides it in and out, with twins for right to left.
  `@ember-joinery/test-support` adds `DrawerHarness`, a `DialogHarness` that drags the drawer
  (`drag()`, `swipe()`, `tapHandle()`) and reads its `direction`, `side`, `activeSnapPoint`,
  `offset` and `isDragging`.
- a73065d: `DropdownMenu` is shadcn's Dropdown Menu, on Radix's: `<DropdownMenu as |m|>` yields Trigger,
  Content, Group, Label, Item (`@variant`, `@inset`, `@onSelect`), LinkItem, CheckboxItem,
  RadioGroup, Separator, Shortcut, Sub (its Trigger and Content) and Portal, a `trigger` modifier
  for your own Button (`<Button {{m.trigger}}>`), and `item` and `checkboxItem` modifiers that
  style your own element as an item (a radio group's `item` and a submenu's `trigger` do the same
  for theirs). The content is a menu in the top layer, below its trigger and
  lined up with its start: the arrow keys, Home, End and typing move between its items, Enter or a
  click selects one, Escape or a press outside closes it, and focus goes back to the trigger.
  Submenus open on hover or the arrow pointing into them, and stay open while the pointer crosses
  other items on its way there; as Radix's, a submenu closes (`@onOpenChange(false)`) when the
  menu it is in closes or it goes away. Every part but LinkItem (always an `<a>`) takes `@as`.
  Modal by default, it keeps focus and the pointer in the menu and makes the page inert. Its
  state is `@open`/`@defaultOpen`/`@onOpenChange`, and it takes ember-primitives' Menu's
  positioning arguments too: `<DropdownMenu @placement="top-end">` places its content, alignment
  and all.
  `@ember-joinery/primitives/dropdown-menu` is the headless one, covering ember-primitives' Menu
  (also exported as `Menu`), and `@ember-joinery/test-support` adds `DropdownMenuHarness`, which
  finds items by their text and opens submenus with `sub()`.
- a73065d: `Empty` is shadcn's empty state. It yields its parts, `Header`, `Media` (with `@variant`,
  `default` or `icon`), `Title`, `Description` and `Content`, each taking `@as`, and a modifier
  for each (`<img {{e.media}}>`). `@ember-joinery/test-support` adds `EmptyHarness`.
- a73065d: `Field` is shadcn's Field family: `Field` (`@orientation` `vertical`, `horizontal` or
  `responsive`, `@invalid`, `@disabled`), `FieldSet`, `FieldLegend` (`@variant`), `FieldGroup`,
  `FieldContent`, `FieldLabel`, `FieldTitle`, `FieldDescription`, `FieldSeparator` and
  `FieldError` (its block, or `@errors`: one message, or a list of distinct ones), with an `as…`
  modifier for each part that has nothing of its own to render. `@ember-joinery/test-support`
  adds `FieldHarness`, `FieldSetHarness` and `FieldGroupHarness`. A radio group's items now name
  their group's `id` (the caller's own, when they give one) in `data-test-jn-owner`, so
  `RadioGroupHarness` finds them inside a Field or a label around them, and the checkable
  harnesses count a control in a disabled `<fieldset>` as disabled.
- a73065d: `FileDrop` and `DocumentFileDrop` are ember-primitives': a zone to drop files on or press to pick
  them, and a way to take files dropped anywhere on the page, filtered by `@accept` as the file
  picker filters them. `@ember-joinery/primitives/file-drop` has the headless ones (with
  `@disabled`, and `accepts`, `filesFrom`, `hasFiles` and `DragState` for a target of your own);
  `@ember-joinery/ember`'s FileDrop is a dashed drop zone, and its DocumentFileDrop covers the page
  with an overlay while files are dragged over it. `@ember-joinery/test-support` adds
  `FileDropHarness`, `DocumentFileDropHarness`, and `dragFilesOver`, `dragFilesAway` and
  `dropFiles`.
- a73065d: `@ember-joinery/file-upload` is a new opt-in add-on, on ember-file-upload: `FileUpload`, file
  uploads in shadcn's look, for one file or many. Its drop zone is a dashed box around a visually
  hidden file input, holding Empty's icon, title and description; it turns `--primary` while files
  are dragged over it and names, in a status region, the files `@accept` turned away (dropped or
  chosen) and, without `@multiple`, those a drop of several left out. Each file the value holds is
  an outlined Item with a preview (an image's own, or an icon for its kind), its name, kind and
  size, and a remove Button. With `@upload`, each chosen file waits in an upload queue with a
  Progress bar that follows ember-file-upload's `progress`, and a failed one shows its error with
  Retry and remove. The value is a list, controlled or not (`@value`, `@defaultValue`,
  `@onValueChange`), holding one file at most without `@multiple`. It yields `Dropzone`, `List`
  and `Queue` for a layout of one's own, takes an ember-file-upload `Queue` (`@queue`), and flips
  right to left; every string is an argument. Removing or retrying a file moves focus to the
  nearest row's button, and a row stays put while others change. Its `/test-support` has
  `FileUploadHarness` and `FileUploadItemHarness`. `@ember-joinery/ember`'s style sheets style its
  parts; nothing in the core packages imports it.
- a73065d: `@ember-joinery/formwright` is a new opt-in package that builds Joinery's forms on Formwright, as
  shadcn's are built on react-hook-form. `setupJoineryForms()` registers Joinery's inputs as
  Formwright controls (`input` and its types, `number`, `currency`, `textarea`, `select`,
  `native-select`, `combobox`, `checkbox`, `checkbox-group`, `radio`, `switch`, `toggle`,
  `toggle-group`, `slider`, `range`, `rating`, `input-otp` and `date-picker`), so Formwright's own
  names render Joinery's components, and makes `JoineryFieldLayout` the layout every field uses:
  shadcn's Field around a FieldLabel, the control, a FieldDescription and a FieldError, or a FieldSet
  under a FieldLegend for a group control, in each control's orientation, or
  `@layout="joinery-vertical"`, `joinery-horizontal` or `joinery-responsive`.
  `registerJoineryControls({ only, except })` and `registerJoineryLayouts()` register them alone, each
  control is exported for `@control={{…}}`, and `asFieldErrors` makes a layout of your own's errors a
  FieldError. A textarea field's `@showCount` shows its count in an Input Group addon, as Formwright's
  own textarea shows one. Its `/test-support` has a field harness for each control on Formwright's
  `FieldHarness` (`InputFieldHarness`, `SelectFieldHarness`, `RadioGroupFieldHarness`,
  `DatePickerFieldHarness`…), each reaching Joinery's own harness for its component, and `@form` and
  `findForm()`, which find a Formwright form inside a Joinery harness, following its portalled and
  top-layer parts, so a form in a dialog is the dialog's. `@ember-joinery/ember`'s `joinery.css` now
  styles Formwright's fields (`formwright.css`): it takes Formwright's wrappers out of the Field's box
  tree and restates the Field's rules one wrapper down. Nothing in the core packages imports it.
- a73065d: `HoverCard` is shadcn's Hover Card, on Radix's: it opens once the pointer has rested on its
  trigger for `@openDelay` (or the trigger has focus), below it, centred and 4px off, and closes
  `@closeDelay` after the pointer leaves both, staying open while text in it is selected; a touch
  doesn't open it. `@ember-joinery/primitives/hover-card` is the headless one, and
  `@ember-joinery/test-support` adds `HoverCardHarness`.
- 17c5b5c: Every string `@ember-joinery/ember`'s components show goes through the app's translator: a
  dialog's and a sheet's Close, the breadcrumb's and pagination's names and links, the combobox's
  buttons, the sidebar's trigger, rail and mobile title, the spinner's Loading, the document file
  drop's prompt, and the Command Dialog's, Message Scroller's and Questionnaire's, which are the
  primitives' messages. They are in `@ember-joinery/ember/messages`; an argument still wins. The
  Calendar's `@locale` defaults to the translator's. `paginationLinkAttributes` takes an optional
  context for the translator, and a `part()` function's `this` is now its modifier, which has the
  app's owner.
- a73065d: `Icon` draws `lucide` icons, imported one at a time (`<Icon @icon={{ArrowUp}} />`), decorative
  unless given `@label`. `@ember-joinery/test-support` adds `IconHarness`.
- a73065d: `InputGroup` is shadcn's Input Group: one input or textarea with addons beside, above or below
  it, drawn as one field. It yields its `Input`, `Textarea`, `Addon` (`@align`), `Button` (`@size`,
  `@variant`) and `Text`, each also a modifier for an element of your own, and `g.control` marks
  a control of your own as the group's. `@ember-joinery/test-support` adds `InputGroupHarness`.
- a73065d: `InputOTP` is shadcn's Input OTP, yielding its `Group`, `Slot` and `Separator`, on a new
  `@ember-joinery/primitives/input-otp`: the `input-otp` library's one invisible native input under
  slots you render, which also covers ember-primitives' `OTP`. Its code is controlled or not
  (`@value`, `@defaultValue`, `@onValueChange`), `@pattern` (`REGEXP_ONLY_DIGITS` and the rest)
  refuses what it doesn't match, every paste goes through `@pasteTransformer`, `@onComplete` hears
  a complete code, `@autoSubmit` submits its form, and a browser's autofill of a code it was sent
  fills it at once. Right to left, its arrow keys follow the slots, which run from the right.
  `@ember-joinery/test-support` adds `InputOTPHarness`, which types, deletes, moves the caret,
  clicks, pastes and autofills as a browser does, and ember-primitives' `fillOTP`.
- a73065d: `Input` is shadcn's Input: a native `<input>` with `@value`, `@defaultValue` and
  `@onValueChange`, and an `asInput` modifier for an input of your own; `inputClasses()` and
  `inputAttributes()` return what both render. `@ember-joinery/test-support` adds `InputHarness`.
- a73065d: `Item` is shadcn's Item, with typed `@variant` and `@size`, `@as`, an `asItem` modifier for your
  own elements and components (`<LinkTo {{asItem}}>`), and its parts, yielded and exported
  (`ItemMedia`, `ItemContent`, `ItemTitle`, `ItemDescription`, `ItemActions`, `ItemHeader`,
  `ItemFooter`); `itemClasses()` and `itemAttributes()` return what it renders. `ItemGroup` is a
  list of items, with a `Separator`, also exported as `ItemSeparator`, whose ARIA is the
  primitives' `separatorAria()`. `@ember-joinery/test-support` adds `ItemHarness` and
  `ItemGroupHarness`.
- a73065d: `Kbd` and `KbdGroup` are shadcn's keyboard keys: a styled `<kbd>`, and a `<kbd>` of them for a
  shortcut, each with `@as`. `@ember-joinery/test-support` adds `KbdHarness` and
  `KbdGroupHarness`.
- a73065d: `@ember-joinery/primitives/label` is Radix's Label: a native `<label>` whose text a double
  click doesn't select (`preventLabelSelection`, for an element of your own). `Label` in
  `@ember-joinery/ember` is shadcn's, on it, with an `asLabel` modifier, and dims beside a
  disabled `peer` control. `@ember-joinery/test-support` adds `LabelHarness`.
- a73065d: `Marker` is shadcn's Marker: an inline status, note, bordered row or labelled separator in a
  conversation, with `@variant`, `@as`, an `asMarker` modifier for your own elements and components
  (`<LinkTo {{asMarker}}>`), and its parts, yielded and exported (`MarkerIcon`, which is hidden
  from assistive technology, and `MarkerContent`); `markerClasses()` and `markerAttributes()`
  return what it renders, as upstream's `markerVariants`. `@ember-joinery/test-support` adds
  `MarkerHarness`.
- a73065d: `@ember-joinery/maskito` is a new opt-in add-on, on Maskito: masked inputs in shadcn's look.
  `MaskedInput` is Joinery's Input with a mask (`@mask`, any Maskito options), whose value is the
  masked text, controlled or not, and which shows a value passed in masked. The `{{maskito}}`
  modifier masks an input or textarea of your own, such as an Input Group's, and every `input`
  listener on it reads the masked text; `maskText()` masks a value from code. The presets,
  `numberMask`, `dateMask`, `timeMask`, `dateTimeMask` and `dateRangeMask`, wrap `@maskito/kit`'s
  generators, with `parseNumber`, `parseDate`, `parseTime` and their `format*` counterparts to read
  and write their text. `PhoneInput` is an Input Group whose addon is a ghost Input Group Button
  opening a Select of countries (flag, name in `@locale`'s language, calling code), and whose input
  `@maskito/phone` masks for the country chosen; its value is the number in E.164 form, or `null`.
  Choosing a country moves the national number to its calling code and sends focus to the input,
  and an international number pasted, dropped or autofilled is read in its own country, which the
  picker switches to (one from a country `@countries` leaves out is turned away); `@countries`
  (whose first country it starts on), `@national`, `@country` and `@metadata` shape it, and the
  picker is named after its input (`Phone country`) unless `@countryLabel` names it. It lays
  itself out right to left with the number still left to right. `isValidPhone`, `formatPhone` and
  `countryOfPhone` check and show stored numbers. Its `/test-support` has `MaskedInputHarness` and
  `PhoneInputHarness`, which type, delete, paste, drop, fill in, undo and redo as a browser does. `@ember-joinery/ember`'s style sheets style its parts; nothing in the
  core packages imports it.
- a73065d: `Menubar` is shadcn's Menubar, on Radix's: `<Menubar as |bar|><bar.Menu as |m|>` yields a
  Trigger and a Content placed as upstream's (below the trigger, at its start, 4px before it and
  8px off), with the Dropdown Menu's items, checkbox and radio items, labels, separators,
  shortcuts and submenus in the menubar's classes and slots, and `trigger`, `item` and
  `checkboxItem` modifiers for your own elements. Its triggers share one tab stop: the arrow keys
  move between them, Enter, Space or ArrowDown open a menu on its first item, and while one is
  open ArrowLeft and ArrowRight (flipped right to left) and the pointer move to the others. Which
  menu is open is `@value`/`@defaultValue`/`@onValueChange`. `@ember-joinery/primitives/menubar`
  is the headless one, and `@ember-joinery/test-support` adds `MenubarHarness`, whose `menu(label)`
  has a Dropdown Menu harness's members for each menu.
- a73065d: `MessageScrollerProvider` is shadcn's Message Scroller: a chat transcript's scroll container that
  opens a saved transcript at the start, the end or the last anchored turn (`@defaultScrollPosition`,
  hidden until it gets there), settles a new `@scrollAnchor` turn near the top with a peek of the
  one before (`@scrollPreviousItemPeek`), follows a streamed reply at the end with `@autoScroll`
  until the reader scrolls away, keeps the reader's row in place when history is prepended, and
  jumps to any row. It yields its styled parts (`Root`, `Viewport`, `Content`, `Item`, `Button`,
  `Visibility`), the commands (`scrollToMessage`, `scrollToEnd`, `scrollToStart`) and the scroll
  state (`scrollable`); the parts are exported on their own too (`MessageScroller`,
  `MessageScrollerItem`…). `@ember-joinery/primitives/message-scroller` is the headless scroller,
  `@shadcn/react`'s, with `MessageScrollerConsumer` and the `messageScrollerButton` modifier. Its
  button, as upstream's, keeps a `tabindex` of your own while it is active, and a click listener of
  yours runs first and can stop the scroll with `preventDefault()`; the styled one takes `@as`.
  `@ember-joinery/test-support` adds `MessageScrollerHarness`.
- a73065d: `Message` is shadcn's Message: one row of a conversation, with `@align` (`start` or `end`),
  `@as`, and its parts, yielded as components and modifiers (`Avatar`, `Content`, `Header`,
  `Footer`). `MessageGroup` stacks consecutive messages from one sender.
  `@ember-joinery/test-support` adds `MessageHarness` and `MessageGroupHarness`.
- a73065d: `NativeSelect` is shadcn's Native Select: the browser's own `<select>` with a chevron (`@icon`),
  typed `@size`, `@value`, `@defaultValue` and `@onValueChange`, yielding its `Option` and
  `OptGroup` parts. `@ember-joinery/test-support` adds `NativeSelectHarness`.
- a73065d: `NavigationMenu` is shadcn's Navigation Menu, on Radix's: a `<nav>` whose `n.List` holds
  `n.Item`s, each a `n.Link` or an `item.Trigger` and its `item.Content`. A trigger opens its
  content on a click, or when the pointer rests on it (at once while another was just open); the
  contents show in a viewport below the list that takes the open one's size and slides each in
  from its trigger's side (`data-motion`), or below their own triggers with `@viewport={{false}}`.
  Tab goes from an open trigger into its links and on, and the arrow keys, Home and End move
  between triggers and links, for a trigger of your own (`{{item.trigger}}`) as for `item.Trigger`.
  `n.Indicator` follows the open trigger, `n.Viewport` places the viewport yourself with
  `@viewport={{false}}`, and `navigationMenuTriggerStyle()` gives a link the trigger's look, its
  padding over the link's, as upstream's tailwind-merge gives it. Its state is
  `@value`/`@defaultValue`/`@onValueChange`. `@ember-joinery/primitives/navigation-menu` is the
  headless one, with `List`, `Item`, `Link`, `Indicator` and `Viewport`, and
  `@ember-joinery/test-support` adds `NavigationMenuHarness`.
- a73065d: `Pagination` is shadcn's: a named `nav` yielding `Content`, `Item`, `Link` (`@isActive`,
  `@size`), `Previous` and `Next` (`@text`, `@label`, `@icon`) and `Ellipsis`. Its links are
  Buttons, ghost or, for the current page, outline with `aria-current="page"`; the `link`,
  `previous` and `next` modifiers make a router's link one, and `paginationLinkClasses()` and
  `paginationLinkAttributes()` return what they render. `@ember-joinery/test-support` adds
  `PaginationHarness`.
- a73065d: `Popover` is shadcn's Popover, on Radix's: `<Popover as |p|>` yields Trigger, Anchor, Content,
  Header, Title, Description, Close and Arrow, and a `trigger` modifier for your own Button
  (`<Button {{p.trigger}}>`). The content is in the top layer while open, placed against its
  trigger (centred, 4px off, flipping to stay in view), closed by Escape or a press outside, with
  focus moving in and back; `@modal` keeps focus and the pointer inside, and hides the rest of
  the page from assistive technology and stops it scrolling. Its state is
  `@open`/`@defaultOpen`/`@onOpenChange`. `@ember-joinery/primitives/popover` is the headless
  one, covering ember-primitives' Popover (`@placement`, `@offsetOptions`, `@flipOptions`,
  `@shiftOptions`, `@middleware`, `@strategy`, and the `reference`, `setReference`, `arrow` and
  `data` yields), and `@ember-joinery/test-support` adds `PopoverHarness`.
- a73065d: `@ember-joinery/power-calendar` is a new opt-in add-on, on ember-power-calendar 2:
  `PowerCalendar`, `PowerCalendarRange` and `PowerCalendarMultiple`, ember-power-calendar's
  calendars drawn as shadcn's Calendar (ghost-Button chevrons around the caption, a grid of ghost
  icon Buttons, today shaded, the chosen days filled, a range's middle shaded as one band, each
  style's `--cell-size` and `--cell-radius`), and `DatePicker` and `DateRangePicker`, which open one
  in a Joinery Popover from an outlined Button or from an Input Group's input that reads typed
  dates. Values are `Date`s at local midnight and ranges `{ from, to }`, controlled or not
  (`@value`, `@defaultValue`, `@onValueChange`), with `@center` for the month shown, `@minDate`,
  `@maxDate`, `@disabledDates` (dates, `YYYY-MM-DD` or weekdays), `@locale`, `@startOfWeek`,
  `@weekdayFormat` and `@showDaysAround`; a range takes `@minRange`, `@maxRange` and
  `@proximitySelection`, several days `@maxLength`, and the pickers `@trigger`, `@placeholder`,
  `@format`, `@id`, `@disabled`, `@invalid`, `@describedBy` and `@open`. The grid is WAI-ARIA's:
  one tab stop, the arrow keys (flipped right to left), Home, End, Page Up and Page Down, past
  days that can't be chosen, each day named by its full date. A picker's button is named by its
  label and the date it shows, and its calendar opens with focus on the chosen day. A native `Date`
  and `Intl` date library is registered for ember-power-calendar unless the app has one
  (`nativeDateLibrary`, `ensureDateLibrary()`), and `formatDate`, `formatDateRange`, `parseDate`,
  `toDate` and `toIsoDate` are exported. Its `/test-support` has `PowerCalendarHarness` and
  `DatePickerHarness`. `@ember-joinery/ember`'s style sheets style its parts
  (`power-calendar.css`); nothing in the core packages imports it.
- a73065d: `@ember-joinery/primitives/progress` is ember-primitives' and Radix's Progress: a
  `progressbar` with its value, max and `@getValueLabel` text in ARIA and data attributes,
  indeterminate without a value, clamping out-of-range values, and yielding an `Indicator` and
  the value, percent and state; `resolveProgress()` returns what it renders. `Progress` in
  `@ember-joinery/ember` is shadcn's, on it, and announces its value, which upstream's leaves off.
  `@ember-joinery/test-support` adds `ProgressHarness`.
- a73065d: `Questionnaire` is shadcn's Questionnaire: a multi-step native form of single-choice,
  multiple-choice, freeform and skippable questions, with progress, validation (its own, or yours
  through `@invalid` and `@message`), navigation buttons that show where they apply, letter or
  number shortcuts, the keyboard of upstream's (arrows between answers and items, flipped right to
  left; `Enter` and `Meta+Enter` to confirm), a controlled or uncontrolled active item
  (`@item`, `@defaultItem`, `@onItemChange`; an item that no longer applies gives way to the
  first, and `@onItemChange` hears it), controlled or default answers (a freeform `Input` takes
  `@value` and `@onValueChange`), a reset that puts them back, development warnings where `@items`
  and the rendered items part, `@as` on every part, and the navigation buttons as modifiers
  (`{{q.next}}`). Its behaviour is `@ember-joinery/primitives/questionnaire`, @shadcn/react's headless
  Questionnaire, whose state classes put their parts on any element, so a card's or a dialog's
  title can be the question (`{{i.title}}`). `@ember-joinery/test-support` adds
  `QuestionnaireHarness`.
- a73065d: `RadioGroup` is shadcn's Radio Group, on Radix's: it yields its `Item`s, which share one tab
  stop, and an arrow key moves focus and the choice, going round (`@loop`) and flipping right to
  left. `@value`, `@defaultValue` and `@onValueChange`, `@disabled` on the group or an item,
  `@required`, `@orientation`, and `@formName` for the hidden native radios it submits in a form.
  `@ember-joinery/primitives/radio-group` is the headless one, and `@ember-joinery/test-support`
  adds `RadioGroupHarness`.
- a73065d: `Rating` is ember-primitives' Rating: a `<fieldset role="radiogroup">` of native radios,
  controlled or not (`@value`, `@defaultValue`, `@onValueChange`), with `@max`, half ratings
  through `@step`, `@readonly`, a display-only mode (`@interactive={{false}}`) that summarises
  itself, and its strings as arguments (`@itemLabel`, `@summary`).
  `@ember-joinery/primitives/rating` is the headless one, whose block lays it out with `Stars`,
  `Item` and `Range`; `@ember-joinery/ember`'s draws lucide's Star in shadcn's terms, in three
  sizes, with half stars. `@ember-joinery/test-support` adds `RatingHarness`, which reads each
  item's state (`stars`) and its icon's text (`starTexts`), and picks a value between the items on
  a range or number input.
- a73065d: `ResizablePanelGroup`, `ResizablePanel` and `ResizableHandle` are shadcn's Resizable: panel
  groups side by side or stacked, nested, with handles a pointer drags and the keyboard moves (APG's
  window splitter), sizes in percent, pixels or font units, collapsible panels, and a layout to save
  (`@defaultLayout`, `@onLayoutChanged`). They sit on `Resizable`, `ResizablePanel` and
  `ResizableHandle` from `@ember-joinery/primitives/resizable`, which follow react-resizable-panels'
  API and cover ember-primitives' `Resizable`. `@ember-joinery/test-support` adds
  `ResizableHarness`, and `sendPointer()` for real pointer events.
- a73065d: `ScrollArea` and `ScrollBar` are shadcn's Scroll Area: native scrolling with scrollbars of the
  style's drawing, which show while the pointer is over the area (`@type` for `scroll`, `auto` or
  `always`). They sit on `ScrollArea` from `@ember-joinery/primitives/scroll-area`, Radix's, with
  its viewport, scrollbars, thumbs and corner as parts. `@ember-joinery/test-support` adds
  `ScrollAreaHarness`.
- a73065d: `Select` is shadcn's Select, on Radix's: `<Select as |s|>` yields Trigger (`@size`), Value
  (`@placeholder`), Content, Group, Label, Item, Separator and Arrow, and a `trigger` modifier.
  The list opens over its trigger with the chosen option on the value (`item-aligned`, the
  default) or below it (`@position="popper"`), with scroll buttons while it scrolls, typeahead on
  the closed trigger and in the list, focus kept inside and the rest of the page inert while it
  is open, a hidden native `<select>` named `@formName` in a form, and a trigger a Field sizes
  as it does upstream's. Its state is
  `@value`/`@defaultValue`/`@onValueChange` and `@open`/`@defaultOpen`/`@onOpenChange`.
  `@ember-joinery/primitives/select` is the headless one, and `@ember-joinery/test-support`
  adds `SelectHarness`.
- a73065d: `@ember-joinery/primitives/separator` is ember-primitives' and Radix's Separator: an `<hr>` by
  default or any tag with `@as`, `@orientation`, and `@decorative` (`role="none"` and
  `aria-hidden`); `separatorAria()` returns its ARIA. `Separator` in `@ember-joinery/ember` is
  shadcn's, on it (a decorative `div` unless told otherwise), with an `asSeparator` modifier.
  `@ember-joinery/test-support` adds `SeparatorHarness`.
- a73065d: `Sheet` is shadcn's Sheet: a Dialog whose Content comes in from an edge of the screen (`@side`:
  `top`, `right`, `bottom` or `left`). `@ember-joinery/test-support` adds `SheetHarness`.
- a73065d: `SidebarProvider` is shadcn's Sidebar: `<SidebarProvider as |sidebar|>` yields the `Sidebar`
  (`@side`, `@variant` of `sidebar`, `floating` or `inset`, and `@collapsible` of `offcanvas`,
  `icon` or `none`), its Header, Content, Footer, Group (Label, Action, Content), Menu (Item,
  Button, Action, Badge, Skeleton, Sub, SubItem, SubButton), Input, Separator, Rail, Inset and
  Trigger, a modifier for each part (`<LinkTo {{sidebar.menuButton isActive=true}}>`), and what
  upstream's `useSidebar()` returns (`state`, `open`, `setOpen`, `openMobile`, `setOpenMobile`,
  `isMobile`, `toggleSidebar`). Its state is its own (`@defaultOpen`) or yours (`@open`,
  `@onOpenChange`); the trigger, the rail and ⌘B/Ctrl+B (`@keyboardShortcut`) toggle it; each
  change is kept in upstream's `sidebar_state` cookie, which `sidebarStateFromCookie()` reads back;
  and below 768px wide (`@mobileBreakpoint`, measured in the window it renders in) it is a Sheet
  with its own open state. A menu button's `@tooltip` names it while the sidebar is collapsed to
  its icons. The trigger adds `aria-expanded`, which upstream's lacks, and keeps a ghost Button's
  resting look while the sidebar is open. Slid off the screen (`offcanvas`), the sidebar hides
  its items from the Tab key and screen readers, which upstream's leaves focusable off the
  screen, and focus inside it goes to the trigger as it closes. `<UseSidebar as |sidebar|>` yields
  the same from the nearest provider around it, as upstream's `useSidebar()` does, so a routed
  page reaches the sidebar without its block params.
  `@ember-joinery/test-support` adds `SidebarHarness`, `SidebarMenuButtonHarness` and
  `SidebarMenuSubButtonHarness`. A floating part's content now also sees Radix Popper's own
  custom properties (`--radix-popper-anchor-width` and the rest), which upstream's sidebar
  examples size their menus by.
- a73065d: `Skeleton` is shadcn's loading placeholder: a pulsing, rounded block in `--muted`, sized with
  classes or CSS of your own, with `@as`. `@ember-joinery/test-support` adds `SkeletonHarness`.
- a73065d: `Slider` is shadcn's Slider, on a new headless `Slider` in `@ember-joinery/primitives/slider`
  (Radix's, covering ember-primitives' too): one `role="slider"` thumb per value, ranges and
  multiple thumbs that pass each other (`@minStepsBetweenThumbs` keeps them apart), a `@step`
  array that snaps to its values, vertical and inverted sliders, right to left through logical
  edges, the APG keys, the pointer, `@onValueCommit`, `@getThumbLabel`, and hidden form inputs
  with `@fieldName`. `@ember-joinery/test-support` adds `SliderHarness`.
- a73065d: `Spinner` is shadcn's loading indicator: lucide's `loader-circle`, turning, with the `status`
  role, `@label` (`Loading` by default) and `@icon` to turn another icon.
  `@ember-joinery/test-support` adds `SpinnerHarness`.
- a73065d: `Switch` is shadcn's Switch, on Radix's, in its `default` and `sm` sizes: `@checked`,
  `@defaultChecked` and `@onCheckedChange`, `@disabled` and `@required`, and a block that renders
  inside the thumb (an icon, say). In a form, a hidden native checkbox beside it submits its
  `name` and `value`. `@ember-joinery/primitives/switch` is the headless one, covering
  ember-primitives' `Switch`, with a `Thumb` you render yourself, and
  `@ember-joinery/test-support` adds `SwitchHarness`.
- a73065d: `Table` is shadcn's responsive table: a native `<table>` in a container that scrolls it
  sideways, yielding `Header`, `Body`, `Footer`, `Row`, `Head`, `Cell` and `Caption`, each also a
  modifier for an element of your own (`<tr {{t.row}}>`), each taking `@as`. While the table is
  wider than its container and has nothing to focus, the container joins the tab order, so the
  keyboard can scroll it. `@ember-joinery/test-support` adds `TableHarness`.
- a73065d: `Tabs` is shadcn's Tabs (`t.List` with `@variant="default"` or `"line"`, `t.Trigger`,
  `t.Content`, and `@orientation="vertical"`), on a new headless `Tabs` and `TabsState` in
  `@ember-joinery/primitives/tabs`, which covers ember-primitives' Tabs too: controlled or not
  (`@value`, `@defaultValue`, and `@onValueChange`, which also hears the value before), the first
  tab selected when no value is given, automatic or manual activation, one tab stop with the arrow
  keys along the orientation (flipped right to left, wrapping unless `@loop={{false}}`), link tabs
  on `<a href>` or `LinkTo` that focus never selects, and the `t.list`, `t.trigger` and
  `t.content` modifiers for your own elements. `@ember-joinery/test-support` adds `TabsHarness`.
- a73065d: `Textarea` is shadcn's Textarea: a native `<textarea>` that grows with its text, with `@value`,
  `@defaultValue` and `@onValueChange`, and an `asTextarea` modifier for a textarea of your own.
  `@ember-joinery/test-support` adds `TextareaHarness`.
- a73065d: The theme. `@ember-joinery/ember` ships shadcn's eight styles compiled to plain CSS in
  `@layer joinery` (Nova as `joinery.css`; Luma, Lyra, Maia, Mira, Rhea, Sera and Vega as
  `styles/<style>.css`), with logical sides so each works right to left; shadcn's tokens in
  OKLCH, light and `.dark` (`tokens.css`, the Neutral base colour, and `themes/<colour>.css` for
  Neutral, Stone, Zinc, Mauve, Olive, Mist and Taupe); and `tailwind.css`, the tokens as
  Tailwind's theme for Tailwind apps.
- a73065d: `@ember-joinery/tiptap` is a new opt-in add-on, on Tiptap 3 and its StarterKit:
  `RichTextEditor`, a rich-text editor in shadcn's look. Its box is an Input Group, with the
  toolbar as its block-start addon and the document where its textarea would be. The toolbar is
  WAI-ARIA's toolbar (one tab stop, the arrow keys, Home and End between its controls, flipped
  right to left): a Dropdown Menu for the text style (a paragraph or a heading, of
  `@headingLevels`), Toggle Group items for bold, italic, underline, strikethrough and code and
  for lists, quotes and code blocks, and ghost Buttons for undo and redo (`aria-disabled` with
  nothing to do), each with a Tooltip naming it and its shortcut (in `aria-keyshortcuts` too), and
  Separators between the groups; `@toolbar` picks the controls. A press with the pointer keeps
  the document's focus and selection; from the keyboard, focus stays in the toolbar. It stores
  HTML, or Tiptap's JSON with `@output="json"` (`''` or `null` when empty), controlled or not
  (`@value`, `@defaultValue`, `@onValueChange`); a new `@value` replaces the document without a
  change. The document is a multi-line `textbox` that a `<FieldLabel for>` names; it takes
  `@placeholder`, `@disabled`, `@readonly` (no toolbar), `@invalid`, `@required` and
  `@describedBy`, and `@starterKit`, `@extensions` and `@onCreate` reach Tiptap. Every string is an
  argument (`@labels`). `toPlainText()` reads HTML and JSON alike. Its `/test-support` has
  `RichTextEditorHarness`. `@ember-joinery/ember`'s style sheets style its parts (the editor's
  type, the toolbar's wrapping); nothing in the core packages imports it.
- a73065d: Toasts, as shadcn's Sonner: sonner 2.0.7 ported. `@ember-joinery/primitives/toast` has
  `toast()` with sonner's methods (`success`, `info`, `warning`, `error`, `loading`, `message`,
  `custom`, `promise`, `dismiss`, `getHistory`, `getToasts`), kept per owner in a `Toasts`
  service so each app and each test has its own (`toastsFor(this)`), and a headless `Toaster`
  with sonner's arguments, markup and data attributes: positions, the stack (three visible,
  expanding on hover, keyboard focus or Alt+T), timers that pause, swipe to dismiss, rich colours,
  close, action and cancel buttons. A new toast reaches the Toasters a microtask later, as
  sonner's does, so `toast()` can be called while a page renders, and `toast.dismiss()` takes
  what `toast.promise()` returns (`{ id, unwrap }`) as well as an id. Its lists are in the top
  layer, so toasts show above dialogs, and are dismissable branches. `@ember-joinery/ember` adds
  `Toaster`, upstream's: lucide's icons, the popover tokens and the theme's radius, a theme that
  follows `.dark`, and sonner's CSS in `joinery.css`; it exports `toast` and `toastsFor` too.
  `@ember-joinery/test-support` adds `ToasterHarness`, `ToastHarness` and `setupToaster(hooks)`.
  sonner's MIT notice is in `NOTICE` and in the built JavaScript and CSS that carry its code.
- a73065d: `ToggleGroup` is shadcn's Toggle Group (`@type="single"` or `"multiple"`, `@variant`, `@size`,
  `@spacing` and `@orientation` for every item), on a new headless `ToggleGroup` and
  `ToggleGroupState` in `@ember-joinery/primitives/toggle-group`: one tab stop with the arrow keys
  moving between items, radios in a single group and toggle buttons in a multiple one, and an
  item modifier, `g.item`, for your own elements. `@ember-joinery/test-support` adds
  `ToggleGroupHarness`.
- a73065d: `Toggle` is shadcn's Toggle, with typed `@variant` and `@size`, on a new headless `Toggle` in
  `@ember-joinery/primitives/toggle` (`aria-pressed` and `data-state`, controlled with `@pressed`
  or not with `@defaultPressed`); the `asToggle` modifier makes your own element a toggle, and
  `toggleClasses()` and `toggleAttributes()` return its look. `@ember-joinery/test-support` adds
  `ToggleHarness`.
- a73065d: `Tooltip` and `TooltipProvider` are shadcn's, on Radix's: a tooltip opens when the pointer
  rests on its trigger (at once by default, as in shadcn's provider) or on focus, describes the
  trigger through `aria-describedby`, lets the pointer cross onto it, and closes on blur, a
  press, Escape or the pointer leaving; it draws its arrow. A provider's tooltips share its
  `@delayDuration`, and the next opens at once just after one closed; tooltips need no provider.
  `@ember-joinery/primitives/tooltip` is the headless pair, and `@ember-joinery/test-support`
  adds `TooltipHarness` and the `hover()` and `unhover()` pointer helpers.
- a73065d: `Trace` is shadcn's Trace, the building block for reasoning, tool calls and sources: a list of
  `TraceLine`s (an icon, a title, a description, and `@status` `running`, `error` or `pending`,
  which colours, dims or shimmers it), whose parts are yielded and exported (`TraceIcon`,
  `TraceTitle`, `TraceDescription`), and `TraceCollapsible`, a row that expands, with its trigger
  (a chevron after the line that turns as it opens, which `@icon` replaces) and its content,
  controlled (`@open`, `@onOpenChange`) or not (`@defaultOpen`). A trace styles any link or
  trigger that wraps a line, a Dialog's, Sheet's, Drawer's, Popover's or menu's trigger included
  (through the root those render, which upstream's Radix roots don't). `@ember-joinery/test-support`
  adds `TraceHarness`, `TraceLineHarness` and `TraceCollapsibleHarness`.

### Patch Changes

- a53c07b: Type checks in package source use `@sindresorhus/is` (`isString`, `isFunction`, …) instead of `typeof`, and a lint rule keeps it that way. `@sindresorhus/is` is a new runtime dependency, so `ember-joinery add` now installs it into the app for most components, `icon` included. `isNumber` rejects `NaN`, so a `NaN` reaching a numeric check now takes the non-number branch.
- a73065d: The share of Tailwind's preflight that joinery.css gives Joinery's parts now takes the markers
  off lists and collapses tables' borders, as upstream's parts expect, and `jn-rtl-flip` mirrors
  an icon right to left, as upstream's right-to-left build does with `cn-rtl-flip`.
- a73065d: `DatePickerHarness` drives a date picker, shadcn's composition of a `Popover` and a `Calendar`
  (there is no date picker component of its own): a `PopoverHarness` with the `calendar` in its
  content and the trigger's `text`, and `pick(day)`, `pickRange(from, to)` and `showMonth(day)`,
  which open the popover, go to the day's month (by the month and year dropdowns where the
  calendar has them, else the previous and next buttons) and press the day. `pickRange()` picks
  just that range whatever range the calendar holds, pressing `from` until the range starts and
  ends there before it presses `to`, and throws when the calendar won't take the range.
  The guide's Date Picker page ports every upstream example: the demo, basic, a range over two
  months, a date of birth, an input, a time picker, natural language and right to left.

  An Input Group addon's margin for a button directly in it (each style's `has-[>button]` rule)
  now also reaches a button inside a Popover's, Tooltip's, Hover Card's, Dialog's, Sheet's,
  Drawer's, Select's or menu's root, which renders an element (display: contents) where Radix's
  renders none: a date picker's calendar button, or a tooltip's or dropdown's button in an addon,
  sits where upstream's does. `build-css.mjs` declares a `style-<name>` variant for each style,
  which a component's hand-written rule uses to restate a sheet's per-style utilities.

- a73065d: Every package's tarball carries Joinery's `LICENSE.md` and `NOTICE`, with the licences and
  notices of what it ports (shadcn/ui, ember-primitives, sonner, recharts and the rest), copied in
  from the repository's root by the package's `prepack`.
- a73065d: Where a style sets `font-sans` or `font-mono` (Kbd's keys), the part takes the page's
  `--font-sans` or `--font-mono` when it sets one, as upstream's take ui.shadcn.com's Geist, and
  Tailwind's system stacks otherwise.
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [17c5b5c]
- Updated dependencies [17c5b5c]
- Updated dependencies [99eab0c]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
  - @ember-joinery/primitives@1.0.0
