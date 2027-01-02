# @ember-joinery/primitives

## 2.6.1

No changes in this release.

## 2.6.0

No changes in this release.

## 2.5.0

### Patch Changes

- e639a7a: An anchored part with an `@alignOffset` now has the correct `data-align` and transform origin with CSS anchor positioning. Before, an offset of more than half of the difference in size between the part and its anchor gave the opposite alignment.
- e639a7a: `Combobox`: the keys of an input method, such as the Enter that ends a composition, no longer choose an item. Backspace removes the last chip also when `@isItemEqualToValue` says that a copy is the same item. Backspace or Delete on a chip moves focus to the chip that takes its place; before, focus was lost. A shortcut such as Cmd+R on a closed trigger no longer chooses an item. `properLinks` leaves a link with `external` beside other words in its `rel` to the browser, and takes a link to the root URL with query params. `Command`: a search with a Turkish `İ`, such as `İii`, no longer stops with an error.
- e639a7a: A `Drawer` that is dragged down from its first snap point now gives `@onDrag` how far toward closed it is, and fades its overlay and its scaled background to match. Before, `@onDrag` got `NaN`. `@onRelease` gets `false` when a fast drag closes a drawer with snap points. Before, it got `true`. When the user lets go at a snap point, the scaled background goes back to its scale. Before, it stayed where the drag left it.
- 499874c: Fix server rendering and hydration for the parts yielded by Message Scroller.
- e639a7a: `InputOTP` takes each character that matches a `@pattern` with the `g` flag. Before, it refused some of them. `dataFromEvent` gives `null` for a disabled field with a name that each object inherits, such as `constructor`.
- 5ca0417: Sync with upstream: shadcn-ui/ui b37b8de and ember-primitives b054fa9.

  - The style sheets take shadcn's new rules. An input group does not show the focus or error ring of a control in a popover inside it.
  - A disabled menu link item (`LinkItem @disabled`) does not follow its link.
  - The command hotkey ignores a `keydown` event with no `key`, such as the event that autofill sends.
  - A rating's range input goes back to the shown value when the value does not change.
  - The default summary of a display-only rating counts up to `@max` when `@step` is less than 1.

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

## 2.3.0

No changes in this release.

## 2.2.0

### Patch Changes

- e5e925a: When `anchorTo` stops, it now removes the `style` attribute that it added. Before, Chrome could
  leave an empty `style=""` on the element. The attribute stays when the element had it before.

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

## 2.0.0

### Minor Changes

- 50c23df: New primitive: `PartRegistry` (`@ember-joinery/primitives/part-registry`). A parent keeps the
  parts that its block declares in it, in the order that they were added. Each part adds itself
  in its constructor and removes itself when it is destroyed. The parent reads `items` after its
  block, so the first render has every part. A part in an `{{#if}}` block registers with no
  backtracking assertion.

  The chart uses this registry. Before, the chart had a private copy of it.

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

### Patch Changes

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
- 23d3bca: The packages accept Harnessed 0.11 and Switchyard 0.8, and keep the versions that they accepted
  before:

  - `@ember-joinery/test-support`: `@harnessed-ts/core` and `@harnessed-ts/ember` are
    `>=0.10.0 <0.12.0` (before, `^0.10.0`).
  - `@ember-joinery/primitives`, `code-block`, `file-upload` and `power-calendar`:
    `@switchyard-ts/core` and `@switchyard-ts/ember` are `>=0.3.0 <0.9.0` (before, `^0.3.0`).

  The gate ran with Harnessed 0.11.0 and Switchyard 0.8.0. A range that keeps the old versions
  lets an app move to the new ones when it is ready. It also lets the app keep one copy of each
  package.

## 1.1.0

### Patch Changes

- 9728270: `focusElement` and `focusFirst` read the focus of the element's own document. In a frame they
  read the page's, so the arrow keys of a roving-focus group (a toolbar, tabs, a toggle group)
  did not move focus there.

## 1.0.1

### Patch Changes

- 2b887bf: Hover cards time their opening and closing with a Switchyard statechart. Nothing changes in how they behave.
- 2b887bf: Tooltips, navigation menus and submenus time their delays with Switchyard statecharts; nothing changes in behavior, except that a controlled tooltip or navigation menu whose parent refuses an open no longer makes the next one skip its delay (a refused tooltip open no longer closes the other tooltips either).
- 2b887bf: The Drawer's modes and timers run on a Switchyard statechart; nothing changes in behavior, apart from these fixes. A close that a controlled `@open` refuses no longer moves it to its first snap point (as vaul's, only a close the drawer itself made does), closing before it has finished opening no longer calls `onAnimationEnd(true)`, a handle tap no longer changes the snap point after the drawer is destroyed, and `settled()` now waits for its animation end, background and nested-drawer timers, and a drawer destroyed while open puts the body's background back. As vaul's, `onAnimationEnd` isn't called for a drawer that renders open.
- 2b887bf: Combobox and the typeahead search (used by Select, menus and `{{typeahead}}`) now keep their modes in Switchyard statecharts; nothing changes in behavior. Fixed: a combobox whose controlled `@open` refuses a close no longer stops filtering, and a combobox reopened while its list animates out filters by what is typed instead of the query it closed with.
- 2b887bf: The date pickers track their modes with a Switchyard chart; nothing changes in behavior, except that a close a controlled `@open` refuses no longer forgets the month paged to or the start of a range. A controlled Dialog no longer calls `@onClose`, nor clears its `returnValue`, for a close or open its `@open` refused, and InputOTP clears its pending selection sync when it goes.
- 2b887bf: `Presence` tracks whether its content is present, exiting or exited with a Switchyard statechart. Nothing changes in how it behaves.
- 2b887bf: Avatar image loading and fallback delay, scroll area scrollbar visibility, and the code block's copy button now run on Switchyard statecharts. Nothing changes in how they behave.
- 2b887bf: Toasts run their life, swipe and auto-close timer on Switchyard statecharts; nothing changes in how they behave. A `toast.promise()` toast dismissed while it waits now stays dismissed, instead of coming back as the success or error toast.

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
- a73065d: `@ember-joinery/primitives/aspect-ratio` is Radix's AspectRatio: content held to `@ratio`,
  with only the styles that hold it, set through the CSSOM. `AspectRatio` in
  `@ember-joinery/ember` is shadcn's, on it. `@ember-joinery/test-support` adds
  `AspectRatioHarness`.
- a73065d: `Avatar` is shadcn's Avatar, with `@size` and its `Image`, `Fallback` and `Badge` parts, and
  `AvatarGroup` with its `Count`. It is built on `@ember-joinery/primitives/avatar`, ember-primitives'
  and Radix's headless Avatar: the image renders once it has loaded, the fallback shows until
  then (after `@delayMs`) and if it fails, the URL goes on the image or the avatar, and the
  avatar yields where its image is; `ImageLoader` loads an image off the page, and tests wait for
  it. `@ember-joinery/test-support` adds `AvatarHarness` and `AvatarGroupHarness`.
- a73065d: `@ember-joinery/primitives/breadcrumb` is ember-primitives' Breadcrumb: a named `nav` around an
  ordered list, yielding a `Separator` that assistive technology skips
  (`breadcrumbSeparatorAria()`). `Breadcrumb` in `@ember-joinery/ember` is shadcn's, yielding
  `List`, `Item`, `Link`, `Page`, `Separator` (lucide's chevron, mirrored right to left, or your
  block or `@icon`) and `Ellipsis`, each also a modifier (`<LinkTo {{b.link}}>`).
  `@ember-joinery/test-support` adds `BreadcrumbHarness`, which drives both.
- a73065d: `Calendar` is shadcn's Calendar, with Joinery's own date picking in place of React DayPicker
  and no date library: `@mode` `single`, `multiple` or `range` (`@value`, `@defaultValue` and
  `@onValueChange`, a `Date`, `Date[]` or `{ from, to }`), month and year dropdowns
  (`@captionLayout`), several months, `@disabled`, `@hidden` and `@modifiers` matchers, week
  numbers, outside days, fixed weeks, and the date grid's keys, right to left too. Names,
  numbers and the week's first day come from Intl in `@locale`; `@calendar` and `@numerals` show
  any calendar Intl knows, such as the Persian one. A `<:day>` block draws what each day shows.
  `@ember-joinery/primitives/calendar` is the headless one, with `CalendarState` and its date
  helpers, and `@ember-joinery/test-support` adds `CalendarHarness`.
- a73065d: `Checkbox` is shadcn's Checkbox, on Radix's: `@checked`, `@defaultChecked` and
  `@onCheckedChange` (controlled or not), the `'indeterminate'` state (`aria-checked="mixed"`),
  `@disabled`, `@required`, and `@icon` and `@indeterminateIcon` to replace its marks. In a form, a
  hidden native checkbox beside it submits its `name` and `value`, and a reset restores it.
  `@ember-joinery/primitives/checkbox` is the headless one, with its `Indicator`, and
  `@ember-joinery/test-support` adds `CheckboxHarness`.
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
- a73065d: `ContextMenu` is shadcn's Context Menu, on Radix's: a right click on `<c.Trigger>` (or a long
  press by touch or pen) opens its content at the pointer, in place of the browser's own menu. Its
  content, items, checkbox and radio items, labels, separators, shortcuts and submenus are the
  Dropdown Menu's, with `context-menu` in their classes and slots, and `{{c.trigger}}` makes your
  own element the trigger, styled as `<c.Trigger>` is. `@onOpenChange` tells you when
  it opens and closes. `@ember-joinery/primitives/context-menu` is the headless one, and
  `@ember-joinery/test-support` adds `ContextMenuHarness`, with `open(point)` for a right click and
  `longPress()`.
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
- a73065d: `FileDrop` and `DocumentFileDrop` are ember-primitives': a zone to drop files on or press to pick
  them, and a way to take files dropped anywhere on the page, filtered by `@accept` as the file
  picker filters them. `@ember-joinery/primitives/file-drop` has the headless ones (with
  `@disabled`, and `accepts`, `filesFrom`, `hasFiles` and `DragState` for a target of your own);
  `@ember-joinery/ember`'s FileDrop is a dashed drop zone, and its DocumentFileDrop covers the page
  with an overlay while files are dragged over it. `@ember-joinery/test-support` adds
  `FileDropHarness`, `DocumentFileDropHarness`, and `dragFilesOver`, `dragFilesAway` and
  `dropFiles`.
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
- 17c5b5c: Joinery's built-in strings can be translated. `@ember-joinery/primitives/i18n` declares the msgid
  contract's `Message` and `Translator`, with `format()` (English: a `plural` by `values.count`, and
  `{name}` placeholders), `translate(context, message, values?)`, which uses the app's
  `translator:main` when it registers one and English otherwise, and `t`, the same for a
  template. Every string the primitives show is a message in `@ember-joinery/primitives/messages`
  (`joinery.<component>.<name>`) and goes through the translator; an argument still wins. Joined
  strings are one message each (`Value {index} of {count}`, `Today, {date}, selected`, `Notifications
{hotkey}`), so a translation orders the words. A calendar's and a combobox's `@locale` default to
  the translator's. `defaultSliderThumbLabel` takes an optional context, and `CalendarState` an
  optional third argument, the component, for the same. `@ember-joinery/test-support` adds
  `setupTranslator(hooks, translator)` and `pseudoTranslator`, a pseudo-locale that wraps every
  string it translates.
- a73065d: `InputOTP` is shadcn's Input OTP, yielding its `Group`, `Slot` and `Separator`, on a new
  `@ember-joinery/primitives/input-otp`: the `input-otp` library's one invisible native input under
  slots you render, which also covers ember-primitives' `OTP`. Its code is controlled or not
  (`@value`, `@defaultValue`, `@onValueChange`), `@pattern` (`REGEXP_ONLY_DIGITS` and the rest)
  refuses what it doesn't match, every paste goes through `@pasteTransformer`, `@onComplete` hears
  a complete code, `@autoSubmit` submits its form, and a browser's autofill of a code it was sent
  fills it at once. Right to left, its arrow keys follow the slots, which run from the right.
  `@ember-joinery/test-support` adds `InputOTPHarness`, which types, deletes, moves the caret,
  clicks, pastes and autofills as a browser does, and ember-primitives' `fillOTP`.
- a73065d: `@ember-joinery/primitives/label` is Radix's Label: a native `<label>` whose text a double
  click doesn't select (`preventLabelSelection`, for an element of your own). `Label` in
  `@ember-joinery/ember` is shadcn's, on it, with an `asLabel` modifier, and dims beside a
  disabled `peer` control. `@ember-joinery/test-support` adds `LabelHarness`.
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
- a73065d: `NativeForm` is ember-primitives' Form, renamed so it can't clash with Formwright's `<Form>`: a
  native `<form>` whose `@onChange` hears its data as an object on every input and on submit.
  `dataFromEvent` reads the same object out of any form's event, converting numbers, dates,
  checkboxes, radios, selects and files as form-data-utils does, and takes Joinery's button
  controls in through their hidden inputs. `@ember-joinery/test-support` adds
  `NativeFormHarness`, whose `pressEnter` submits the form from a field as the browser does.
- a73065d: `native-value` gives an `<input>`, `<textarea>` or `<select>` Radix's value pattern:
  `{{nativeValue value= defaultValue= onValueChange=}}`. Controlled, the control shows `value` and
  a change the caller doesn't pass back is undone; uncontrolled, it keeps its own value. A form
  reset goes back to the starting value and says so, and a select shows its value again when its
  options change.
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
- a73065d: A part's attribute can be a function of the element's own value, so a part merges a list with
  the caller's instead of replacing it: `'aria-describedby': own => joinTokens(mine, own)`, asked
  again whenever either side changes. `joinTokens()` joins space-separated lists without repeats.
  A Questionnaire item uses it to keep a caller's `aria-describedby` and `aria-keyshortcuts`, as
  upstream merges them.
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
- a73065d: `@ember-joinery/primitives/command` adds `Command`, cmdk's command menu, headless: typing filters
  the items with cmdk's command score (or `@filter`) and shows the best first, groups and
  separators hide with nothing to show, Empty shows when nothing matches, and the arrows, Home and
  End, Ctrl+N/J/P/K and Alt+arrow move the selection while focus stays in the input; Enter clicks
  the selected item. It covers ember-primitives' CommandPalette too: `@search` and
  `@onSearchChange`, `@onSelect`, `@hotkey` and `@onOpen`, link items, and a `role="status"` that
  announces the result count (`@resultsText`). `CommandDialog` puts a Command in a modal dialog,
  with a `@hotkey` that opens and closes it. `@ember-joinery/test-support` adds `CommandHarness`
  and `CommandDialogHarness`.
- a73065d: `dialog` and `alert-dialog`: Radix's Dialog and AlertDialog, headless, covering ember-primitives'
  Dialog and Modal. `<Dialog as |d|>` yields Trigger, Overlay, Content, Title, Description and
  Close, a modifier for each part you render yourself (`<Button {{d.trigger}}>`), and its state
  (`isOpen`, `open`, `toggle`, `setOpen`, `returnValue`), controlled or not (`@open`,
  `@defaultOpen`, `@onOpenChange`). Its content sits in the top layer; Escape and a press outside
  close it; focus moves in and back. A modal one traps focus, makes the rest of the page inert and
  locks the page's scroll; both animate out. A `<form method="dialog">` inside closes it, and
  `@onClose` hears its `returnValue`. `<AlertDialog>` is always modal, with the `alertdialog` role,
  focus on Cancel, and Action and Cancel parts. `scroll-lock`: `lockScroll()` and `{{scrollLock}}`,
  as react-remove-scroll. `hide-others`: `hideOthers()` and `inertOthers()`, as the aria-hidden
  package.
- a73065d: `drawer`: vaul's Drawer (1.1.2), headless, covering ember-primitives' Drawer. `<Drawer as |d|>`
  is a Dialog with gestures: it yields a Dialog's parts with vaul's attributes, a `Handle`, a
  `Nested` drawer and its state (`isDragging`, `direction`, `activeSnapPoint`,
  `setActiveSnapPoint`…). A drag along its axis moves it, fades its overlay and closes it when let
  go far or fast enough (`@closeThreshold`); `@direction` puts it on any edge (left and right are
  the inline start and end); `@snapPoints` gives it places to rest, controlled or not
  (`@activeSnapPoint`, `@onActiveSnapPointChange`), with `@fadeFromIndex` and
  `@snapToSequentialPoint`; `@shouldScaleBackground` scales `[data-vaul-drawer-wrapper]` back;
  `@dismissible={{false}}` leaves closing to you; `@handleOnly`, `@onDrag`, `@onRelease`,
  `@onAnimationEnd` and `@repositionInputs` are vaul's. Focus moves to the drawer itself when it
  opens (`@autoFocus` for its first field).
- a73065d: ember-primitives' components that shadcn has no counterpart for, one subpath export each:
  `scroller` (`Scroller`, which yields `scrollToTop`, `scrollToBottom`, `scrollToLeft`,
  `scrollToRight`, `scrollToStart` and `scrollToEnd`), `zoetrope` (`Zoetrope`: a row that scrolls a
  page at a time, instantly for reduced motion, right to left too, and without trapping Tab),
  `hero` (`Hero`), `sticky-footer` (`StickyFooter`), `link` (`Link`, active-aware, with
  `aria-current` and `data-active`), `external-link` (`ExternalLink`), `heading` (`Heading`, whose
  level comes from the sections around it, and `getSectionHeadingLevel`), `incremental-each`
  (`IncrementalEach`, which renders a long list a batch at a time) and `shadowed` (`Shadowed`, a
  shadow root, with `@includeStyles`). The layouts bring their own rules, in `@layer joinery`, with
  nothing to import; an app with CSS layers of its own names `joinery` ahead of them, as
  joinery.css and the Tailwind setup do, for its layers to win. `@ember-joinery/test-support` adds `ScrollerHarness`, `ZoetropeHarness`,
  `HeroHarness`, `StickyFooterHarness`, `LinkHarness`, `ExternalLinkHarness`, `HeadingHarness` and
  `ShadowedHarness`, ember-primitives' shadow DOM helpers (`findInShadow`, `findShadow`,
  `findInFirstShadow`, `hasShadowRoot`), and `data-test-jn-wrapper`: a component that wraps your
  content marks its root with it, and the parts inside belong to the component around it.
- a73065d: Focus, one subpath export each, ported from Radix and covering what ember-primitives gets from
  tabster, with nothing to set up: `focus-scope` (`FocusScope`, `{{focusScope}}` and
  `createFocusScope`: focus moves in, can be trapped or loop, and returns when the scope goes;
  scopes stack, and trapped ones add focus guards), `roving-focus` (`RovingFocusGroup` and
  `RovingFocus`: one tab stop, the arrow keys, Home and End, right to left, loop, a remembered and
  an active item, a controlled tab stop), `typeahead` (`{{typeahead}}`, `Typeahead`,
  `getNextMatch`) and `focus` (`focusable` queries, `focusFirst`, `focusElement`, and
  `{{restoreFocus}}`, which keeps focus from falling to `<body>` when its element is removed).
  `@ember-joinery/test-support` adds `tab()`, `tabOrder()`, `pressKey()`, `typeKeys()` and
  `RovingFocusGroupHarness`.
- a73065d: The primitives' foundations, one subpath export each: `controllable-state` (Radix's
  controlled-or-uncontrolled pattern, as `controllable(this, 'open', false)`), `id` (`idFor`, the
  ids a component's parts share; one-off ids use Ember's own `uniqueId`), `direction`
  (`DirectionProvider` and `getDirection`), `as` and `part` (the `@as` tag swap and the part
  modifiers that let any element, `LinkTo` included, be a part), `presence` (keeps a part mounted
  through its exit animation), `visually-hidden` (`VisuallyHidden` and `{{visuallyHidden}}`),
  `keys` (`Key` and `KeyCombo`), `color-scheme` (system, light or dark, saved, synced across tabs,
  applied to `<html>`; replaces next-themes) and `service` (one instance per owner, for app-wide
  state that tests must not share). `@ember-joinery/test-support` adds `KeyHarness`,
  `KeyComboHarness` and `setupColorScheme`.
- a73065d: Layering, anchoring, portals and dismissal, one subpath export each. `layer`: `{{topLayer}}`
  puts an element in the browser's top layer with the Popover API (`popover="manual"`, or `auto`
  for the browser's light dismiss), nested layers always above their parents. `anchor`:
  `anchorTo`, `FloatingUI` and `anchor()` place an element against another with CSS anchor
  positioning where the browser has it and Floating UI (offset, flip, shift, size, arrow, hide)
  otherwise or when `globalThis.JOINERY_ANCHOR_FALLBACK` is set, taking both Radix's Popper
  arguments and ember-primitives' floating-ui ones, setting `data-side`, `data-align` and the
  `--jn-anchor-*` custom properties; with ember-primitives' `exposeMetadata` and `flipTo`
  middleware. `dismiss`: the dismiss stack (`{{dismissable}}`, `{{dismissableBranch}}`,
  `registerDismissable`), as Radix's `DismissableLayer`: Escape closes only the top layer, and
  pointers and focus outside close the layers they leave, nested layers counting as inside their
  parents. `portal`: ember-primitives' `Portal`, `PortalTargets`, `PortalTarget` and `wormhole`,
  with `<body>` as Radix's default target. `@ember-joinery/test-support` adds `press`,
  `pressOutside`, `pressEscape`, `isInTopLayer`, `placementOf` and `setupAnchorFallback`.
- a73065d: ember-primitives' app utilities, one subpath export each: `store` (`createStore`, one instance
  per context, owner or none, with `findOwner` and `isOwner`), `service` (now also `(service "router")` for a
  registered service, and `asyncService` for one loaded on demand), `head` (`InHead`),
  `body-class` (`{{bodyClass}}`), `iframe` (`inIframe`, `notInIframe`), `load` (a component that
  loads another), `qp` (`qp`, `withQP`, `castToBoolean`), `link-helper` (the `link` helper:
  external, active, and a routed click, with `isExternalLink`, `isActiveLink` and
  `dynamicSegments`), `proper-links` (`@properLinks`, `setupProperLinks`,
  `shouldHandle`), `viewport` (`viewport()` and `InViewport`), `on-resize` (`{{onResize}}`),
  `resize-observer` (`resizeObserver()` and `ignoreROError`), `dom-context` (`Provide` and `Consume`) and `narrowing` (`isString`,
  `isElement`, `isNewable`, `isNonNullableObject`, `Newable`). `@ember-joinery/test-support` adds `setupRouting` and
  `getRouter`, and `waitForObservers` and `scrollIntoView` for what the observers report.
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
- a73065d: `Slider` is shadcn's Slider, on a new headless `Slider` in `@ember-joinery/primitives/slider`
  (Radix's, covering ember-primitives' too): one `role="slider"` thumb per value, ranges and
  multiple thumbs that pass each other (`@minStepsBetweenThumbs` keeps them apart), a `@step`
  array that snaps to its values, vertical and inverted sliders, right to left through logical
  edges, the APG keys, the pointer, `@onValueCommit`, `@getThumbLabel`, and hidden form inputs
  with `@fieldName`. `@ember-joinery/test-support` adds `SliderHarness`.
- a73065d: `Switch` is shadcn's Switch, on Radix's, in its `default` and `sm` sizes: `@checked`,
  `@defaultChecked` and `@onCheckedChange`, `@disabled` and `@required`, and a block that renders
  inside the thumb (an icon, say). In a form, a hidden native checkbox beside it submits its
  `name` and `value`. `@ember-joinery/primitives/switch` is the headless one, covering
  ember-primitives' `Switch`, with a `Thumb` you render yourself, and
  `@ember-joinery/test-support` adds `SwitchHarness`.
- a73065d: `Tabs` is shadcn's Tabs (`t.List` with `@variant="default"` or `"line"`, `t.Trigger`,
  `t.Content`, and `@orientation="vertical"`), on a new headless `Tabs` and `TabsState` in
  `@ember-joinery/primitives/tabs`, which covers ember-primitives' Tabs too: controlled or not
  (`@value`, `@defaultValue`, and `@onValueChange`, which also hears the value before), the first
  tab selected when no value is given, automatic or manual activation, one tab stop with the arrow
  keys along the orientation (flipped right to left, wrapping unless `@loop={{false}}`), link tabs
  on `<a href>` or `LinkTo` that focus never selects, and the `t.list`, `t.trigger` and
  `t.content` modifiers for your own elements. `@ember-joinery/test-support` adds `TabsHarness`.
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

### Patch Changes

- a53c07b: Type checks in package source use `@sindresorhus/is` (`isString`, `isFunction`, …) instead of `typeof`, and a lint rule keeps it that way. `@sindresorhus/is` is a new runtime dependency, so `ember-joinery add` now installs it into the app for most components, `icon` included. `isNumber` rejects `NaN`, so a `NaN` reaching a numeric check now takes the non-number branch.
- a73065d: `anchor()` and `{{anchorTo}}` set the anchor's size (`--jn-anchor-width`, `--jn-anchor-height`)
  before they measure the floating element, and the Floating UI fallback places it again when
  those properties change its size, as Radix's Popper does. So an element as wide as its anchor (a
  Dropdown Menu's content) is placed at its own size the first time, and doesn't resize after it is
  placed. A transition of the element's own on the properties that place it is cut short, so it
  doesn't slide into place, and the browser's "ResizeObserver loop" message isn't reported as an
  error.
- a73065d: `Field` is shadcn's Field family: `Field` (`@orientation` `vertical`, `horizontal` or
  `responsive`, `@invalid`, `@disabled`), `FieldSet`, `FieldLegend` (`@variant`), `FieldGroup`,
  `FieldContent`, `FieldLabel`, `FieldTitle`, `FieldDescription`, `FieldSeparator` and
  `FieldError` (its block, or `@errors`: one message, or a list of distinct ones), with an `as…`
  modifier for each part that has nothing of its own to render. `@ember-joinery/test-support`
  adds `FieldHarness`, `FieldSetHarness` and `FieldGroupHarness`. A radio group's items now name
  their group's `id` (the caller's own, when they give one) in `data-test-jn-owner`, so
  `RadioGroupHarness` finds them inside a Field or a label around them, and the checkable
  harnesses count a control in a disabled `<fieldset>` as disabled.
- 99eab0c: Built-in strings follow a live change of the translator's `locale`: a carousel's slide names
  (`1 of 5`) and an input OTP's fallback name (`One-time password`) are set again in the new
  language, not only on the next render. A date range picker reads typed text with the range
  message it writes (`{from} – {to}`, or its translation), so a translated separator reads back,
  and a dash, a hyphen or `to` still split English.
- a73065d: Every package's tarball carries Joinery's `LICENSE.md` and `NOTICE`, with the licences and
  notices of what it ports (shadcn/ui, ember-primitives, sonner, recharts and the rest), copied in
  from the repository's root by the package's `prepack`.
