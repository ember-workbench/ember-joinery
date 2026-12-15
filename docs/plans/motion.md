# Plan: performant motion for all shells and controls

- Status: draft, for the owner to review. This file is a plan. It changes no code.
- Owner: Joe Gaudet.
- Date: 2026-12-10. Source read at `main` `89e582f`.
- Scope: `ember-joinery` (packages, guide, site) and the Joinery card of `joegaudet.github.io`.

**Format of this plan.** `CLAUDE.md` says that a new plan is a skillsaw page, not Markdown. The
task for this plan asked for one Markdown file and no other change. Work package 0 converts this
file to a skillsaw PRD page. See open question 1.

## 1. Goal and rules

Each shell and each control of Joinery moves fast and at the correct time. One setting gives the
amount of motion. The guide and the two marketing sites show the setting and obey it.

These rules come from the device tests. Each rule has a short name. The inventory and the work
packages use the names.

| Rule         | Text                                                                                                                                                                                               |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `no-layout`  | A motion changes only `transform`, `translate`, `scale`, `rotate`, `opacity` and `clip-path`. A surface has its final box. It grows from the circle of its button with `clip-path` or a transform. |
| `on-input`   | The motion starts in the input handler. Keep a cheap element mounted while it is closed, or set the start attribute before the render.                                                             |
| `still-blur` | A moving element has no `backdrop-filter` when a still element can carry it. Blur radii are small and fixed. No full-page blurred copy outside a camera view.                                      |
| `no-mask`    | A scroll box has no `mask-image`. A gradient overlay gives the scroll fade.                                                                                                                        |
| `no-script`  | No script work runs for each frame. No DOM copy runs during a motion. A canvas loop runs only while its source is visible, at 30 frames a second at most.                                          |
| `will-brief` | `will-change` is set only for the time of a motion.                                                                                                                                                |
| `keep`       | A control that two states share in the same place does not move and does not animate again.                                                                                                        |
| `one-press`  | Each pressable control has the same press motion, from one token.                                                                                                                                  |
| `calm-close` | A close motion does not overshoot. A full-screen surface does not overshoot on open.                                                                                                               |
| `stagger`    | A stagger counts the visible controls in order. It does not use `nth-child` of wrappers.                                                                                                           |
| `one-level`  | Each motion reads the level from one place. No component has its own `prefers-reduced-motion` query.                                                                                               |
| `re-read`    | Code that depends on the window size reads the size again on a timer. It ignores a reading while the document is hidden.                                                                           |
| `tap-first`  | A pushed page renders a placeholder at once. The data fills it later. The motion does not wait for the data.                                                                                       |

## 2. Inventory

### 2.1 Risk classes

Each row has one primary class. Other classes that apply are in parentheses.

| Class | Meaning                                                                                                      | Rule broken              |
| ----- | ------------------------------------------------------------------------------------------------------------ | ------------------------ |
| `L`   | A layout property animates (`height`, `width`, `left`, `block-size`, `margin`, `padding`).                   | `no-layout`              |
| `S`   | The motion starts late: the part mounts on open, or a render or a data load is between input and motion.     | `on-input`, `tap-first`  |
| `P`   | The paint is costly: a `backdrop-filter` on a moving or full-screen element, or a mask on a scroll box.      | `still-blur`, `no-mask`  |
| `J`   | Script runs for each frame, or an observer or timer does work during a motion.                               | `no-script`, `re-read`   |
| `M`   | The motion is missing, or it ignores the level (no press, an endless animation with no rule, its own query). | `one-press`, `one-level` |
| `OK`  | The motion uses compositor properties and starts in time. It needs the tokens and the level only.            | none                     |

### 2.2 How motion is written now

- The eight style sheets (`packages/ember/src/styles/*.css`) are ports of upstream. They use
  Tailwind classes with `@apply`. The line numbers below are for `nova.css`. The other seven
  styles have the same motion classes at other lines.
- `packages/ember/src/css/setup.css` imports `tw-animate-css`. Its `animate-in` and `animate-out`
  use the keyframes `enter` and `exit`. They change `opacity`, `scale` and `translate` only. The
  default duration is 150 ms and the default curve is `ease`.
- `transition-all` and `transition` (Tailwind) use 150 ms and `cubic-bezier(0.4, 0, 0.2, 1)`.
- `packages/ember/src/css/shadcn.css` holds upstream's `accordion-down` and `accordion-up`
  keyframes (`height`), the `scroll-fade-*` utilities (`mask-image`, lines 125 to 230) and the
  shimmer.
- `Presence` (`packages/primitives/src/presence.gts`) renders a part when `@present` becomes
  true. It keeps the part until its exit animation ends. `@forceMount` keeps the part rendered.
  The column "Mounts on open" says "Presence" when the part uses it.
- Four places read `prefers-reduced-motion` in script. Seven style sheets have their own media
  query. No shared token and no shared level exist.

### 2.3 Shells

| Shell                                                                                                                     | Files                                                                                                                                                        | What animates now                                                                                                                                                      | Properties, duration, curve                                                                                  | Mounts on open                                  | Class            |
| ------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ | ----------------------------------------------- | ---------------- |
| `AppShell` (on `main`)                                                                                                    | `packages/ember/src/components/app-shell.gts`, `app-shell.css`                                                                                               | Nothing. The skip link changes `transform` with no transition (`app-shell.css:71`).                                                                                    | None.                                                                                                        | No.                                             | `M`              |
| `AppShell` device shell (PR #60, not merged; the content can change)                                                      | `shell-toolbar.gts`, `shell-toolbar.css`, `app-shell.*`, `packages/primitives/src/system-rail.ts`                                                            | Rail, surfaces (sheet, take-over, modal, menu), context menu, splash, mirror backdrop. The findings give the faults.                                                   | `top`, `left`, `width`, `height`, `border-radius` keyframes. A 72 px blur. A clone 250 ms after each change. | Yes. The start attribute is 20 to 30 ms late.   | `L` (S, P, J, M) |
| `WindowFrame`                                                                                                             | `window-frame.gts`, `window-frame.css`                                                                                                                       | Nothing.                                                                                                                                                               | None.                                                                                                        | No.                                             | `OK`             |
| `TitleBar`, `Toolbar`, `StatusBar`                                                                                        | `title-bar.*`, `toolbar.*`, `status-bar.*`                                                                                                                   | Nothing. Their buttons have no press motion.                                                                                                                           | None.                                                                                                        | No.                                             | `M`              |
| `Page`                                                                                                                    | `page.gts`, `page.css`                                                                                                                                       | Nothing. The header is sticky.                                                                                                                                         | None.                                                                                                        | No.                                             | `OK`             |
| `SplitView`                                                                                                               | `split-view.gts`, `split-view.css:131-152`                                                                                                                   | The floating column slides. The backdrop fades. Displace mode changes `width` in one step. With glass, the moving column carries a 40 px blur (`materials.css`).       | `translate` 200 ms `ease-out`; `opacity` 200 ms `ease-out`. Its own `no-preference` query.                   | No. The column stays mounted (`data-floating`). | `P` (M)          |
| `Inspector`                                                                                                               | `inspector.gts`, `inspector.css`                                                                                                                             | The wide pane opens in one step (`data-state`, no transition). The compact pane is a `Sheet` (`inspector.gts:144`). A `ResizeObserver` measures (`inspector.gts:454`). | None for the pane. See `Sheet`.                                                                              | Compact: Presence.                              | `M` (S)          |
| `Sidebar`                                                                                                                 | `sidebar.gts`, `sidebar.css:63,79,263`, `nova.css:1116,1164,1172`                                                                                            | Container, gap, rail, group label and menu button change size. The mobile sidebar is a `Sheet` (`sidebar.gts:530`). A `resize` listener measures (`sidebar.gts:376`).  | `left`, `right`, `width`, `margin`, `height`, `padding` 200 ms `linear`.                                     | Mobile: Presence.                               | `L` (J, S)       |
| `NavigationStack`                                                                                                         | `navigation-stack.gts:216-246`, `navigation-stack.css:24-95`                                                                                                 | A view transition slides the old and the new page. It starts after `transition.retry()` and a render. Tests skip it.                                                   | `transform: translateX` 350 ms `cubic-bezier(0.32, 0.72, 0, 1)`. Its own `matchMedia` and its own query.     | The new page renders inside the transition.     | `S` (M)          |
| `NavigationBar`                                                                                                           | `navigation-bar.gts`, `navigation-bar.css:74-110`                                                                                                            | The large title shows by scroll (`animation-timeline: scroll()`).                                                                                                      | Scroll-driven keyframes. Its own `no-preference` query.                                                      | No.                                             | `OK`             |
| `TabBar`                                                                                                                  | `tab-bar.gts:252`, `tab-bar.css:50,198,278`                                                                                                                  | The bar and the search field change height when the bar minimizes. Items have no press motion.                                                                         | `block-size` 200 ms `ease`. Its own `reduce` query.                                                          | No.                                             | `L` (M)          |
| `Sheet` (also the compact `Inspector` and the mobile `Sidebar`)                                                           | `sheet.gts`, `sheet.css:12,17`, `nova.css:1087,1091`                                                                                                         | The overlay fades and has a 4 px `backdrop-filter`. The content fades and slides 2.5 rem from its side.                                                                | `opacity`, `translate` 200 ms `ease-in-out`; overlay 100 ms.                                                 | Presence.                                       | `S` (P)          |
| `PullToRefresh`                                                                                                           | `pull-to-refresh.gts`, `pull-to-refresh.css:41-78`                                                                                                           | The indicator follows the pointer and returns. The arrow turns.                                                                                                        | `transform` 200 ms `ease`; `rotate` 150 ms `ease`. Its own `reduce` query.                                   | No.                                             | `OK`             |
| Materials (glass)                                                                                                         | `packages/ember/src/css/materials.css:28-37,156`                                                                                                             | No motion. A `backdrop-filter` of 12, 20, 30 or 40 px is on `::before` of each glass bar and panel. It moves when its element moves.                                   | None.                                                                                                        | No.                                             | `P`              |
| Guide shells, iOS (6): `ios-list`, `-settings`, `-sheet`, `-stack`, `-tabs`, `-toolbar`                                   | `docs-app/app/examples/ios-*.gts` and folders                                                                                                                | `AppShell`, `NavigationStack`, `NavigationBar`, `TabBar`, `Sheet`. No CSS of their own with motion.                                                                    | As the components.                                                                                           | As the components.                              | `S`              |
| Guide shells, iPadOS (4): `ipados-inspector`, `-split-three`, `-split-two`, `-tabs-sidebar`                               | `docs-app/app/examples/ipados-*.gts` and folders                                                                                                             | `SplitView`, `Inspector`, `TabBar`, `Sidebar`.                                                                                                                         | As the components.                                                                                           | As the components.                              | `L`              |
| Guide shells, macOS (6): `macos-document`, `-inspector`, `-settings-sidebar`, `-settings-tabs`, `-sidebar`, `-three-pane` | `docs-app/app/examples/macos-*.gts` and folders                                                                                                              | `WindowFrame`, `TitleBar`, `SplitView`, `Inspector`, `Tabs`.                                                                                                           | As the components.                                                                                           | As the components.                              | `M`              |
| Guide shells, web (16): `web-aside` to `web-stacked`                                                                      | `docs-app/app/examples/web-*.gts` and folders                                                                                                                | `Sidebar`, `Sheet`, `MessageScroller`, `NavigationMenu`. `web-docs` and `web-sidebar` have motion classes of their own.                                                | As the components.                                                                                           | As the components.                              | `L`              |
| Other shell examples                                                                                                      | `docs-app/app/examples/app-shell-*.gts`, `window-frame-*.gts`, `split-view-*.gts`, `inspector-*.gts`, `tab-bar-*.gts`, `navigation-*.gts`, `materials-*.gts` | The component examples of each shell part.                                                                                                                             | As the components.                                                                                           | As the components.                              | `L`              |

### 2.4 Controls that mount on open

| Control                                    | Files                                                                                         | What animates now                                                                                                                                                                                                     | Properties, duration, curve                                                                                                                          | Mounts on open              | Class      |
| ------------------------------------------ | --------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------- | ---------- |
| `Dialog`                                   | `dialog.gts`, `dialog.css`, `nova.css:469,473`, `packages/primitives/src/-private/dialog.gts` | The overlay fades with a 4 px `backdrop-filter`. The content fades and scales from 0.95.                                                                                                                              | `opacity`, `scale` 100 ms `ease`.                                                                                                                    | Presence.                   | `S` (P)    |
| `AlertDialog`                              | `alert-dialog.gts`, `nova.css:51,55`                                                          | As `Dialog`.                                                                                                                                                                                                          | `opacity`, `scale` 100 ms `ease`.                                                                                                                    | Presence.                   | `S` (P)    |
| `Drawer`                                   | `drawer.gts`, `drawer.css:12`, `vaul.css:36-119`, `packages/primitives/src/drawer/`           | The drawer slides and follows the pointer. The overlay fades with a 4 px blur. `will-change: transform` is always set (`vaul.css:36`). `requestAnimationFrame` and `resize` listeners run (`drawer/parts.gts:60-65`). | `transform` 500 ms `cubic-bezier(0.32, 0.72, 0, 1)`; `opacity` 500 ms.                                                                               | Yes (`@forceMount` exists). | `S` (P, J) |
| `Popover`                                  | `popover.gts`, `nova.css:932`, `packages/primitives/src/popover.gts`, `-private/popper.gts`   | The content fades, scales from 0.95 and slides 0.5 rem from its side.                                                                                                                                                 | `opacity`, `scale`, `translate` 100 ms `ease`.                                                                                                       | Presence.                   | `S`        |
| `HoverCard`                                | `hover-card.gts`, `nova.css:674`                                                              | As `Popover`.                                                                                                                                                                                                         | 100 ms `ease`.                                                                                                                                       | Presence.                   | `S`        |
| `Tooltip`                                  | `tooltip.gts`, `nova.css:1386`                                                                | As `Popover`.                                                                                                                                                                                                         | 150 ms `ease` (no `duration-100`).                                                                                                                   | Presence.                   | `S`        |
| `DropdownMenu` and its sub-menu            | `dropdown-menu.gts`, `nova.css:543,583`, `packages/primitives/src/-private/menu.gts`          | As `Popover`.                                                                                                                                                                                                         | 100 ms `ease`.                                                                                                                                       | Presence.                   | `S`        |
| `ContextMenu` and its sub-menu             | `context-menu.gts`, `nova.css:420,460`                                                        | As `Popover`.                                                                                                                                                                                                         | 100 ms `ease`.                                                                                                                                       | Presence.                   | `S`        |
| `Menubar` and its sub-menu                 | `menubar.gts`, `nova.css:812,856`                                                             | As `Popover`. The top menu has no exit motion.                                                                                                                                                                        | 100 ms `ease`.                                                                                                                                       | Presence.                   | `S`        |
| Translucent menus (`.jn-menu-translucent`) | `nova.css:1456`                                                                               | No motion (`animate-none!`). A 40 px `backdrop-filter` is on `::before`.                                                                                                                                              | None.                                                                                                                                                | Presence.                   | `P` (M)    |
| `Select`                                   | `select.gts`, `select.css:22`, `nova.css:1025`, `packages/primitives/src/select.gts`          | As `Popover`. No motion when the list aligns to the trigger. A 50 ms interval scrolls the list (`select.gts:838`).                                                                                                    | 100 ms `ease`.                                                                                                                                       | Presence.                   | `S` (J)    |
| `Combobox`                                 | `combobox.gts`, `nova.css:302`                                                                | As `Popover`.                                                                                                                                                                                                         | 100 ms `ease`.                                                                                                                                       | Presence.                   | `S`        |
| `Command`                                  | `command.gts`, `command.css`, `packages/primitives/src/command.gts:647,925`                   | No motion of its own. A `MutationObserver` and a `ResizeObserver` measure the list.                                                                                                                                   | None.                                                                                                                                                | In a `Dialog`.              | `J`        |
| `NavigationMenu`                           | `navigation-menu.gts`, `nova.css:869-901`                                                     | The content slides 13 rem and fades. The viewport scales from 0.9. The icon turns. The positioner moves by `top` and `left`.                                                                                          | `translate`, `opacity`; `scale` 100 ms; `rotate` 300 ms; `top`, `left`, `right`, `bottom` 300 ms `cubic-bezier(0.22, 1, 0.36, 1)`; `transition-all`. | Presence.                   | `L` (S, J) |
| `Toaster` (Sonner port)                    | `toaster.gts`, `toaster.css:42`, `sonner.css:84-756`, `packages/primitives/src/toast/`        | A toast slides, fades, changes height and follows a swipe. A loading icon turns.                                                                                                                                      | `transform`, `opacity`, `height` 400 ms; swipe 200 ms `ease-out`. Its own `reduce` query (`sonner.css:736`).                                         | Yes, on each toast.         | `L` (M)    |

### 2.5 Controls that open in place

| Control                   | Files                                                                 | What animates now                                                                   | Properties, duration, curve       | Mounts on open | Class   |
| ------------------------- | --------------------------------------------------------------------- | ----------------------------------------------------------------------------------- | --------------------------------- | -------------- | ------- |
| `Accordion`               | `accordion.gts`, `accordion.css:25`, `nova.css:17`, `shadcn.css:9-31` | The panel changes height. The trigger uses `transition-all`.                        | `height` 200 ms `ease-out`.       | Presence.      | `L` (S) |
| `Collapsible`             | `collapsible.gts`, `packages/primitives/src/collapsible.gts`          | No motion in Joinery's CSS. An app adds its own.                                    | None.                             | Presence.      | `M`     |
| `Trace` (its collapsible) | `trace.gts`, `trace.css:74-115`, `nova.css:1689`                      | The panel changes height. The icon turns.                                           | `height` 200 ms; `rotate` 150 ms. | Presence.      | `L`     |
| `Tabs`                    | `tabs.gts`, `tabs.css:32,47`                                          | The trigger uses `transition-all`. Its line fades. The content changes in one step. | 150 ms.                           | No.            | `M`     |
| `CodeBlock` (show more)   | `packages/code-block/src/`, `code-block.css:27,34`                    | The actions fade. The scroll box has `scroll-fade-x` (`mask-image`).                | `opacity` 150 ms.                 | No.            | `P`     |
| `Questionnaire`           | `questionnaire.gts`, `questionnaire.css:42,87`                        | Colours change. The `questionnaire-animated` example adds motion of its own.        | Colours 150 ms.                   | No.            | `OK`    |

### 2.6 Press, toggle and value controls

| Control                                                                                       | Files                                                                     | What animates now                                                                       | Properties, duration, curve   | Class |
| --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- | ----------------------------- | ----- |
| `Button`, `ButtonGroup`                                                                       | `button.gts`, `button.css:12`, `nova.css:155`                             | `transition-all`. The press moves the button down 1 px (`active:translate-y-px`).       | All properties 150 ms.        | `M`   |
| `Toggle`, `ToggleGroup`                                                                       | `toggle.css`, `toggle-group.css`, `nova.css:1348`                         | `transition-all`. No press motion.                                                      | All properties 150 ms.        | `M`   |
| `Switch`                                                                                      | `switch.css:12,17`, `nova.css:1263`                                       | The thumb slides. The track uses `transition-all`.                                      | `translate` 150 ms.           | `OK`  |
| `Checkbox`, `RadioGroup`                                                                      | `checkbox.css:17`, `nova.css:289`                                         | Colours change. The mark shows in one step (`transition-none`).                         | Colours 150 ms.               | `OK`  |
| `Slider`                                                                                      | `slider.css`, `nova.css:1246`, `packages/primitives/src/slider.gts:515`   | The thumb ring grows. The thumb follows the pointer.                                    | `color`, `box-shadow` 150 ms. | `OK`  |
| `Progress`                                                                                    | `progress.gts:32`, `progress.css:17`                                      | The bar moves by `transform: translateX`. It uses `transition-all`.                     | All properties 150 ms.        | `OK`  |
| `Rating`                                                                                      | `rating.css:85`                                                           | Colours change.                                                                         | Colours 150 ms.               | `OK`  |
| `Badge`, `Item`, `Table` row, `Breadcrumb` link, `Attachment` card                            | `nova.css:101,138,1293`, `item.css:17`, `attachment.css:12`               | Colours change. `Badge` uses `transition-all`.                                          | Colours 100 to 150 ms.        | `OK`  |
| Fields: `Input`, `Textarea`, `NativeSelect`, `InputGroup`, `Select` trigger, `Combobox` chips | `nova.css:350,683,906,1009,1343,1403`                                     | The border and the ring change.                                                         | `color`, `box-shadow` 150 ms. | `OK`  |
| `InputOTP`                                                                                    | `input-otp.css`, `nova.css:696,700`                                       | The caret blinks with no end and no rule for the level. The slot uses `transition-all`. | `opacity`, 1000 ms, endless.  | `M`   |
| `Pagination`, `Calendar`, `PowerCalendar` buttons                                             | `pagination.css`, `calendar.css`, `packages/power-calendar/src/-private/` | Colours change. No press motion. I did not read the calendar's month change in depth.   | Colours 150 ms.               | `M`   |
| `Sidebar` menu button, `TabBar` item, `TitleBar` controls                                     | `nova.css:1172`, `tab-bar.css`, `title-bar.css`                           | No press motion.                                                                        | None.                         | `M`   |

### 2.7 Endless, scroll and pointer motion

| Control                                                       | Files                                                                                             | What animates now                                                                                                  | Properties, duration, curve                    | Class   |
| ------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------- | ------- |
| `Skeleton`                                                    | `skeleton.css:12`                                                                                 | It pulses with no end. No rule for the level.                                                                      | `opacity` 2 s, endless.                        | `M`     |
| `Spinner`, the toast loading icon                             | `spinner.css:12`, `toaster.css:42`                                                                | It turns with no end. No rule for the level.                                                                       | `rotate` 1 s `linear`, endless.                | `M`     |
| `Marker` (shimmer)                                            | `marker.css`, `shadcn.css:540-644`                                                                | A gradient moves across the text. Each frame paints. It has its own `reduce` query.                                | `background-position` 2 s `linear`, endless.   | `P`     |
| `MessageScroller`                                             | `message-scroller.css:17,32`, `packages/primitives/src/message-scroller/state.ts:112,361,393,688` | The scroll box has `scroll-fade-b` (`mask-image`). The button slides and fades. Observers and a frame loop scroll. | `translate`, `scale`, `opacity` 200 or 400 ms. | `P` (J) |
| `Attachment` list                                             | `attachment.css:72`                                                                               | The scroll box has `scroll-fade-x` (`mask-image`).                                                                 | None.                                          | `P`     |
| `ScrollArea`                                                  | `scroll-area.css:17,22`, `packages/primitives/src/scroll-area/`                                   | The scrollbar changes colour. It mounts with Presence.                                                             | Colours 150 ms.                                | `OK`    |
| `Carousel`                                                    | `packages/carousel/src/`, `carousel.css`                                                          | Embla moves the track from script. It does not read the level.                                                     | `transform` from script.                       | `J` (M) |
| `Chart`                                                       | `packages/chart/src/-private/cartesian.ts:990-997`                                                | Script sets a transition. It has its own `matchMedia`.                                                             | `transform` 400 ms `ease`.                     | `M`     |
| `Scene`                                                       | `packages/scene/src/`, `scene.css`                                                                | A WebGL canvas draws. I did not read the loop in depth.                                                            | Canvas.                                        | `J`     |
| `Zoetrope`, `Scroller` (primitives)                           | `packages/primitives/src/zoetrope.gts:52,212,242`, `scroller.gts:103`                             | Smooth scroll. Its own `matchMedia`. A `MutationObserver` and a frame callback measure.                            | `scroll-behavior: smooth`.                     | `M` (J) |
| `Resizable`                                                   | `resizable.css`, `packages/primitives/src/resizable/state.ts:301`                                 | The panels follow the pointer. This changes layout by design.                                                      | Sizes from the pointer, no transition.         | `OK`    |
| `PanZoom`, `ImageEditor`, `CameraControls`, gesture primitive | `pan-zoom.gts`, `image-editor.gts`, `camera-controls.gts`, `packages/primitives/src/gesture/`     | The content follows the pointer with an inline `transform`.                                                        | `transform` from the pointer, no transition.   | `OK`    |
| `CameraCapture`, `CallControls`                               | `camera-capture.*`, `call-controls.*`                                                             | A video shows. The buttons have no press motion.                                                                   | None.                                          | `M`     |
| `FileDrop`, `FileUpload`, `DocumentFileDrop`                  | `file-drop.css:10,18`, `file-upload.css:20`                                                       | Colours change. The document overlay covers the page with an 8 px `backdrop-filter`.                               | Colours 150 ms.                                | `P`     |

### 2.8 Count by primary class

The inventory has 66 rows. A row can hold a group of components.

| Class | Rows | Names                                                                                                                                                                                                                                         |
| ----- | ---- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `L`   | 10   | Device shell, `Sidebar`, `TabBar`, guide shells iPadOS, guide shells web, other shell examples, `NavigationMenu`, `Toaster`, `Accordion`, `Trace`                                                                                             |
| `S`   | 14   | `NavigationStack`, `Sheet`, guide shells iOS, `Dialog`, `AlertDialog`, `Drawer`, `Popover`, `HoverCard`, `Tooltip`, `DropdownMenu`, `ContextMenu`, `Menubar`, `Select`, `Combobox`                                                            |
| `P`   | 8    | `SplitView`, Materials, translucent menus, `CodeBlock`, `Marker`, `MessageScroller`, `Attachment` list, file drop                                                                                                                             |
| `J`   | 3    | `Command`, `Carousel`, `Scene`                                                                                                                                                                                                                |
| `M`   | 16   | `AppShell`, bars, `Inspector`, guide shells macOS, `Collapsible`, `Tabs`, `Button`, `Toggle`, `InputOTP`, calendar and pagination buttons, shell buttons, `Skeleton`, `Spinner`, `Chart`, `Zoetrope` and `Scroller`, camera and call controls |
| `OK`  | 15   | `WindowFrame`, `Page`, `NavigationBar`, `PullToRefresh`, `Questionnaire`, `Switch`, `Checkbox`, `Slider`, `Progress`, `Rating`, badge group, fields, `ScrollArea`, `Resizable`, pointer group                                                 |

## 3. The motion system

### 3.1 Where the tokens live

- New file: `packages/ember/src/css/motion.css`. `packages/ember/build-css.mjs` imports it into
  `@layer joinery`, after `materials.css` and before the style sheet. Each style gets it, as each
  style gets the materials.
- The public tokens start with `--motion-`. Private values start with `--jn-motion-`. This is the
  same pattern as `--material-*` and `--jn-material-*`.
- An app overrides a token in its own CSS. Its rule is outside `@layer joinery`, so it wins.
- `scripts/build-css.test.mjs` gets a test: each style has the tokens, and no rule is outside the
  layer.

### 3.2 Tokens

```css
/* packages/ember/src/css/motion.css (in @layer joinery) */
:where(:root, [data-jn-motion='full']) {
  /* Durations */
  --motion-duration-press-in: 120ms;
  --motion-duration-press-out: 270ms;
  --motion-duration-fade: 120ms; /* cross-fade, and each motion at the reduced level */
  --motion-duration-popup: 180ms; /* menus, popovers, tooltips */
  --motion-duration-set: 350ms; /* set change */
  --motion-duration-surface-open: 380ms; /* sheet, modal, drawer: 340 to 420 ms felt right */
  --motion-duration-surface-close: 260ms; /* 210 to 340 ms felt right */
  --motion-duration-page: 350ms; /* push and pop */
  --motion-stagger-start: 60ms;
  --motion-stagger-step: 40ms; /* 60, 100, 140, 180 ms */

  /* Curves */
  /* prettier-ignore */
  --motion-spring-bouncy: linear(0, 0.082, 0.271, 0.497, 0.711, 0.886, 1.009, 1.083, 1.116, 1.118, 1.102, 1.076, 1.049, 1.025, 1.007, 0.994, 0.988, 0.986, 0.986, 0.989, 0.992, 0.995, 1);
  /* prettier-ignore */
  --motion-spring-smooth: linear(0, 0.051, 0.171, 0.321, 0.474, 0.615, 0.734, 0.831, 0.904, 0.956, 0.992, 1.013, 1.025, 1.03, 1.029, 1.027, 1.022, 1.018, 1.013, 1.01, 1.006, 1.004, 1);
  /* prettier-ignore */
  --motion-spring-full: linear(0, 0.058, 0.18, 0.321, 0.455, 0.573, 0.671, 0.75, 0.812, 0.86, 0.897, 0.924, 0.945, 0.96, 0.971, 0.979, 0.985, 0.989, 0.992, 0.994, 0.996, 0.997, 1);
  /* prettier-ignore */
  --motion-ease-calm: linear(0, 0.271, 0.488, 0.657, 0.784, 0.875, 0.936, 0.973, 0.992, 0.999, 1);

  /* Shapes */
  --motion-press-scale: 0.9;
  --motion-grow-from: 0.9; /* the start scale of a small surface */
  --motion-slide-distance: 100%; /* a surface from an edge */
  --motion-page-under: 30%; /* how far the page below moves */
}
```

The curves are samples of a damped spring. `bouncy` has a damping ratio of 0.56 and a peak of
1.12. `smooth` has 0.745 and a peak of 1.03. `full` is critically damped and has no overshoot.
`calm` is `1 - (1 - t)^3`: fast at the start and slow at the end. Work package 1 tunes them on
the device against the prototype.

| Curve                    | Use                                                                 |
| ------------------------ | ------------------------------------------------------------------- |
| `--motion-spring-bouncy` | Press release, set change, small menus.                             |
| `--motion-spring-smooth` | A shared element. A popover or a card that is not full screen.      |
| `--motion-spring-full`   | A full-screen surface on open. A card that slides in. Push and pop. |
| `--motion-ease-calm`     | Each close. Each fade.                                              |

### 3.3 Named motions

Each named motion is a class and a state attribute. A component adds the class to its part. The
part modifier sets the state. No component writes its own keyframes for these.

| Name     | Class             | State attribute                                                  | Properties                         | Open                                                    | Close                                    |
| -------- | ----------------- | ---------------------------------------------------------------- | ---------------------------------- | ------------------------------------------------------- | ---------------------------------------- |
| Press    | `jn-motion-press` | `:active` or `data-pressed`                                      | `scale`                            | To `--motion-press-scale` in 120 ms, `calm`.            | Back in 270 ms, `bouncy`.                |
| Grow     | `jn-motion-grow`  | `data-open`, `data-closed`                                       | `scale`, `opacity`, or `clip-path` | `popup` time, `bouncy` (small) or `full` (full screen). | `surface-close` or `popup` time, `calm`. |
| Slide    | `jn-motion-slide` | `data-open`, `data-closed`, `data-side`                          | `translate`                        | `surface-open` time, `full`.                            | `surface-close` time, `calm`.            |
| Fade     | `jn-motion-fade`  | `data-open`, `data-closed`                                       | `opacity`                          | `fade` time, `calm`.                                    | `fade` time, `calm`.                     |
| Set      | `jn-motion-set`   | `data-motion-set` on the group, `--jn-motion-index` on each item | `scale`, `opacity`, `translate`    | `set` time, `bouncy`, with the stagger.                 | `fade` time, `calm`, no stagger.         |
| Push/pop | `jn-motion-page`  | `data-motion="push"` or `"pop"`                                  | `translate`, `opacity`             | `page` time, `full`.                                    | `page` time, `full`.                     |
| Shared   | `jn-motion-keep`  | `data-motion-keep="<name>"`                                      | none                               | It does not move.                                       | It does not move.                        |

Rules for each named motion:

1. **Press.** One rule covers each pressable control: `Button`, `Toggle`, `Tabs` trigger, `TabBar`
   item, `Sidebar` menu button, menu items of the device shell, title bar and toolbar controls.
   The rule has no layout condition. The press starts on `pointerdown`.
2. **Grow.** The surface has its final box before the motion. A small surface scales from
   `--motion-grow-from` at the `transform-origin` of its anchor side. A surface of the device
   shell grows from the circle of its button: `clip-path: circle(var(--jn-motion-r) at var(--jn-motion-x) var(--jn-motion-y))`
   to a circle that covers the box. The handler sets the three values from the button's rectangle.
   A full-screen surface uses `full` and does not overshoot.
3. **Slide.** The distance is in `translate`, not in `left` or `inset`. The overlay is a different
   element and uses Fade. The `backdrop-filter` is on a still element.
4. **Fade.** Two elements that cross-fade share one box. No size changes.
5. **Set.** The script that shows the set writes `--jn-motion-index` on each visible item, in
   order: 0, 1, 2, 3. The delay is `calc(var(--motion-stagger-start) + var(--jn-motion-index) * var(--motion-stagger-step))`.
   A wrapper has no index. An item with `data-motion-keep` has no motion.
6. **Push and pop.** The new page renders a placeholder at once (`tap-first`). The page below
   moves `--motion-page-under` the other way. Where the browser has view transitions, the
   component can use them, with the same tokens.
7. **Shared.** A control with the same `data-motion-keep` name in the old and the new state stays.
   The Set motion skips it. A view transition gives it `view-transition-name` so it does not
   cross-fade.

Rules for all motions:

- `will-change` is set by the state attribute of a running motion only (`[data-motion-running]`).
  A helper removes the attribute on `animationend`, `transitionend` and `animationcancel`.
- No `transition-all`. A rule names its properties. The ports keep upstream's class list, and
  `motion.css` sets `transition-property` for those parts after the style sheet.
- No component has a `prefers-reduced-motion` query. See section 4.

### 3.4 The ports keep upstream's shapes

The ports from shadcn/ui use `tw-animate-css`. It reads `--tw-duration`, `--tw-ease`,
`--tw-enter-scale` and the other `--tw-enter-*` and `--tw-exit-*` values. `motion.css` sets these
from the tokens for each ported part, after the style sheet. So a `Dialog` keeps upstream's shape
(fade and scale from 0.95). It takes its time and its curve from the tokens, and it obeys the
level. The style sheets do not change, so `port-styles` and the parity comparison stay the same.
See open question 2.

### 3.5 Start on the input

Three patterns, in order of preference:

1. **Stay mounted.** A cheap surface stays in the DOM while closed (`@forceMount`, with `inert`
   and `visibility: hidden` at rest). The handler changes one attribute. Use it for the device
   shell surfaces, `Sheet` frames, the `SplitView` column and the `Inspector` pane.
2. **Frame first.** For a part with costly content, the empty frame (overlay and box) stays
   mounted. The handler starts the motion on the frame. The content renders into the frame during
   the motion, a placeholder first.
3. **Attribute before render.** The handler calls `beginMotion(element, 'open')` from
   `@ember-joinery/primitives/motion`. It sets `data-state` in the same task as the input. The
   render then writes the same value. `Presence` gets `@keepMounted` for patterns 1 and 2.

The measurement (section 5) decides which popups need pattern 1 or 2. A 180 ms popup can pass
with one render before its first frame. The budget decides, not a guess.

## 4. The amount-of-motion setting

### 4.1 Levels

| Level     | What the user sees                                                                                                          |
| --------- | --------------------------------------------------------------------------------------------------------------------------- |
| `full`    | All motions, with springs.                                                                                                  |
| `reduced` | No springs. No scale and no slide. Short fades only (`--motion-duration-fade`). A spinner turns. A skeleton does not pulse. |
| `none`    | No motion. Each change shows in one step. A spinner shows a still icon.                                                     |

### 4.2 How it relates to the system setting

- The system setting is the default. `prefers-reduced-motion: reduce` gives `reduced`. No
  preference gives `full`.
- The user can choose a level in the app. That choice wins, also when it is `full` on a system
  that asks for less. Only the user's choice can do this.
- The app can set a ceiling. A ceiling can only lower the level. An app cannot give more motion
  than the system asks for.
- Resolved level = the user's choice, or the lower of the system level and the ceiling.

### 4.3 CSS: one attribute

`data-jn-motion="full | reduced | none"` goes on a root. It can be `<html>` or an element in the
page. It is the same pattern as `data-jn-material` and `data-jn-transparency`. With no attribute,
the media query decides.

```css
/* packages/ember/src/css/motion.css, continued */
@media (prefers-reduced-motion: reduce) {
  :where(:root:not([data-jn-motion])) {
    /* the same values as the reduced level */
  }
}

:where([data-jn-motion='reduced']) {
  --motion-spring-bouncy: var(--motion-ease-calm);
  --motion-spring-smooth: var(--motion-ease-calm);
  --motion-spring-full: var(--motion-ease-calm);
  --motion-duration-press-in: 0s;
  --motion-duration-press-out: 0s;
  --motion-duration-popup: var(--motion-duration-fade);
  --motion-duration-set: var(--motion-duration-fade);
  --motion-duration-surface-open: var(--motion-duration-fade);
  --motion-duration-surface-close: var(--motion-duration-fade);
  --motion-duration-page: var(--motion-duration-fade);
  --motion-stagger-start: 0s;
  --motion-stagger-step: 0s;
  --motion-press-scale: 1;
  --motion-grow-from: 1;
  --motion-slide-distance: 0px;
  --motion-page-under: 0%;
  --jn-motion-loop: paused; /* skeleton, shimmer, caret */
}

:where([data-jn-motion='none']) {
  /* the reduced values, and: */
  --motion-duration-fade: 0s;
  --jn-motion-loop: paused;
  --jn-motion-spin: paused; /* spinner */
}
```

How one component reads it: it does not. It uses the tokens. A level changes the tokens, so the
component changes. An animation with a duration of `0s` still sends `animationend`, so `Presence`
continues to work.

```css
/* A port: packages/ember/src/css/motion.css */
:where(.jn-dialog-content) {
  --tw-duration: var(--motion-duration-popup);
  --tw-ease: var(--motion-spring-smooth);
  --tw-enter-scale: var(--motion-grow-from);
}
:where(.jn-dialog-content[data-closed]) {
  --tw-ease: var(--motion-ease-calm);
}

/* An endless animation */
:where(.jn-skeleton) {
  animation-play-state: var(--jn-motion-loop, running);
}
```

An app sets a token or a level in its own CSS or markup:

```html
<html data-jn-motion="reduced"></html>
```

```css
:root {
  --motion-duration-surface-open: 340ms;
  --motion-press-scale: 0.94;
}
```

### 4.4 Script: one service and one helper

New module: `packages/primitives/src/motion.ts`, exported as `@ember-joinery/primitives/motion`.
It follows `color-scheme.ts`.

```ts
export type MotionLevel = 'full' | 'reduced' | 'none'
export type MotionPreference = 'system' | MotionLevel
export const MOTION_STORAGE_KEY = 'joinery-motion'

export class Motion {
  /** The user's choice. 'system' until the user chooses. Stored under MOTION_STORAGE_KEY. */
  preference: MotionPreference
  /** The level from the system setting. It re-reads on a `change` event and on a timer. */
  readonly system: MotionLevel
  /** The app's ceiling. It can only lower the level. */
  ceiling: MotionLevel
  /** The level in use. It writes `data-jn-motion` on the root when it differs from `system`. */
  readonly level: MotionLevel
  setPreference(preference: MotionPreference): void
}

/** The service of the owner of `context`, as `colorScheme(context)`. */
export function motion(context: object): Motion

/** The level at an element: the nearest `data-jn-motion`, or the system level. */
export function motionLevel(element?: Element): MotionLevel

/** A token as a number of milliseconds at an element, for script-driven motion. */
export function motionDuration(element: Element, token: string): number

/** Sets the start state in the input handler. Also marks the motion as running. */
export function beginMotion(element: Element, state: string): void

/** An inline script for `<head>`. It sets `data-jn-motion` before the first paint. */
export function motionScript(options?: { storageKey?: string; ceiling?: MotionLevel }): string
```

Script-driven motion uses the helper, not `matchMedia`:

```ts
// packages/ember/src/components/navigation-stack.gts
if (motionLevel(this.#root) === 'none') return
const duration = motionDuration(this.#root, '--motion-duration-page')
```

The four `matchMedia('(prefers-reduced-motion: reduce)')` calls change to this:
`navigation-stack.gts:225`, `zoetrope.gts:212`, `chart/src/-private/cartesian.ts:997` and the
guide example `chat/message-animated.gts:14`. The service ignores a reading while
`document.hidden` is true (`re-read`).

### 4.5 Template: a provider and a control

New component: `packages/ember/src/components/motion.gts`, with its harness, tests, guide page,
parity map and changeset.

```gts
import { Motion, MotionControl } from '@ember-joinery/ember/components/motion'
<template>
  {{! A level for a part of the page. With no @level it uses the service. }}
  <Motion @level="reduced">
    <Dialog />
  </Motion>

  {{! Three radio items: Full, Reduced, None. It shows the level in use and its source. }}
  <MotionControl />
</template>
```

- `<Motion @level>` puts `data-jn-motion` on its element. `@ceiling` sets the app's ceiling.
- `<MotionControl>` is a `ToggleGroup` with three items and a "System" reset. It calls
  `setPreference`. Its text says where the level comes from: "Reduced, from your system" or
  "Full, your choice". This answers the finding that a device with reduced motion looks broken.

### 4.6 Tests

New file: `packages/test-support/src/motion.ts`.

```ts
import { setupMotion, setMotion, MotionControlHarness } from '@ember-joinery/test-support'

module('Dialog', function (hooks) {
  setupRenderingTest(hooks)
  setupMotion(hooks, 'none') // the level for each test of the module; it resets after each test

  test('it uses short fades at the reduced level', async function (assert) {
    setMotion('reduced') // or setMotion(element, 'reduced') for a part of the page
    // …
  })
})
```

- `setupMotion(hooks, level)` sets `data-jn-motion` on the test's root and removes it after.
- `setMotion(level)` changes it inside a test.
- Each harness of a part that moves gets `motion`: `{ level, running, properties }`. `properties`
  lists the animated properties from `element.getAnimations()`. A test can assert that a motion
  uses only compositor properties.
- The default of the test suites does not change in this plan. See open question 5.

## 5. Measurement

### 5.1 The script

New script: `scripts/motion-report.mjs`, run as `pnpm motion`. It uses `playwright-core`, as
`scripts/parity.mjs` does. It drives the built guide's parity route (`/parity/<name>`), with a
new `?motion=full|reduced|none` parameter.

A map names what to measure: `motion/map/<component>.json`, one entry for each named motion of
each component.

```json
{
  "component": "dialog",
  "example": "dialog-demo",
  "motions": [
    {
      "name": "grow",
      "open": { "action": "click", "target": "[data-slot=dialog-trigger]" },
      "close": { "action": "key", "key": "Escape" },
      "moves": "[data-slot=dialog-content]",
      "layout": "none"
    }
  ]
}
```

For each motion, at each level, the script records:

| Record                | How                                                                                                                                                                                               |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Animated properties   | `element.getAnimations({ subtree: true })` and `effect.getKeyframes()` in the page, on the first frame.                                                                                           |
| Input to first frame  | A capture listener stores `event.timeStamp`. A frame loop reads the computed `transform`, `opacity` and `clip-path` of `moves`. The first frame with a change gives the time and the frame count. |
| Frame times           | A Chromium trace (`Tracing.start` with `devtools.timeline` and the frame category). The script takes the time between frames from the start to the end of the motion.                             |
| Frame times, slow CPU | The same, with `Emulation.setCPUThrottlingRate` at 4.                                                                                                                                             |
| Layout in the motion  | `Layout` events in the trace after the first frame and before the last.                                                                                                                           |
| Large paint           | `Paint` events in that range with a clip larger than 25% of the viewport.                                                                                                                         |
| Static faults         | In the page: `will-change` at rest, a `backdrop-filter` on `moves` or on an ancestor that moves, a `mask-image` on a scroll box.                                                                  |

The output is `motion/report/<component>.json` and one `motion/report/index.html` table.

### 5.2 Budgets

| Budget               | No throttle                                                                | Processor 4 times slower              |
| -------------------- | -------------------------------------------------------------------------- | ------------------------------------- |
| First frame          | The first frame after the input moves (at most 1 frame).                   | At most 2 frames.                     |
| Frame time           | No frame over 20 ms.                                                       | No frame over 50 ms. 95% under 34 ms. |
| Layout in the motion | 0. A map entry can say `"layout": "bounded"` with a reason.                | The same.                             |
| Large paint          | 0 after the first frame.                                                   | The same.                             |
| Animated properties  | Only `transform`, `translate`, `scale`, `rotate`, `opacity`, `clip-path`.  | The same.                             |
| Level `reduced`      | No `scale`, `translate` or `clip-path` keyframes. No duration over 150 ms. | The same.                             |
| Level `none`         | No animation with a duration over 0.                                       | The same.                             |

### 5.3 CI without flaky failures

- **Hard gate, exact checks.** Animated properties, layout count, large paint count, static
  faults, level rules, and the first frame as a frame count. These do not depend on the speed of
  the runner. A new test, `scripts/motion.test.mjs`, also fails when a component in the inventory
  has no map.
- **Soft gate, time checks.** The script runs each motion 5 times and takes the median. It
  compares the median with the budget and with `motion/baseline.json`. The job fails only when
  the median is over the budget and more than 25% over the baseline. If not, it writes a warning
  to the job summary.
- The job is `motion` in `.github/workflows/ci.yml`. It starts as report-only (work package 3).
  Work package 20 makes the exact checks a hard gate.
- The exact checks also run in headless WebKit (`playwright-core` `webkit`). The time checks run
  in Chromium only, because they need the trace and the throttle.
- The browser has a fixed viewport (390 by 844, scale 3) and `--enable-gpu-rasterization` off, so
  two runs paint the same.

### 5.4 A frame report on a real phone

- New guide page: `docs-app/app/templates/getting-started/motion-report.md`, with the component
  `docs-app/app/components/motion-report.gts`. It lists each motion of the map. A person taps
  "Run". The page runs the motion 10 times. It records the time from the input to the first frame
  and each frame time, with `requestAnimationFrame` and, where the browser has it, the
  `long-animation-frame` observer. It shows the worst frame, the 95% frame and the first-frame
  time against the budgets.
- "Copy report" gives the JSON. The person pastes it in the pull request.
- The page states the device, the browser and the level in use.
- On Android, `pnpm motion --cdp http://localhost:9222` (after `adb forward`) runs the full
  script on the phone, with the trace.
- On iOS, the page gives the frame times. For layout and paint, the person uses the Timelines
  tab of Safari Web Inspector over USB. The page lists the steps.
- The recorder runs only while a run is active, so it obeys `no-script` at rest.

## 6. The guide and the sites

### 6.1 The guide (`docs-app/`)

| Change                         | Files                                                                                                                                                 | Content                                                                                                                                            |
| ------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| New Motion page                | `docs-app/app/templates/getting-started/motion.md`                                                                                                    | The rules, each token with a live sample, each named motion with a live example, the levels, the setting, how to override, how to test.            |
| Live examples                  | `docs-app/app/examples/motion-press.gts`, `-grow.gts`, `-slide.gts`, `-fade.gts`, `-set.gts`, `-page.gts`, `-keep.gts`, `-levels.gts`, `-control.gts` | One for each named motion, one that shows the three levels side by side, one for `<MotionControl>`. Each has a test in `docs-app/tests/examples/`. |
| Component page                 | `docs-app/app/templates/components/motion.md`                                                                                                         | `<Motion>` and `<MotionControl>`, with the copy command.                                                                                           |
| Primitive page                 | `docs-app/app/templates/primitives/motion.md`                                                                                                         | The service, `motionLevel`, `motionDuration`, `beginMotion`, `motionScript`.                                                                       |
| Testing page                   | `docs-app/app/templates/getting-started/testing.md`                                                                                                   | `setupMotion`, `setMotion`, the `motion` field of a harness.                                                                                       |
| Frame report page              | `docs-app/app/templates/getting-started/motion-report.md`                                                                                             | See 5.4.                                                                                                                                           |
| A toggle in the guide's header | `docs-app/app/templates/application.gts`                                                                                                              | `<MotionControl>` beside the dark mode toggle. It shows the level and its source on each page.                                                     |
| A switcher on each example     | `docs-app/app/components/example.gts`                                                                                                                 | A "Motion" switcher beside the glass switcher. It puts `data-jn-motion` on the preview.                                                            |
| The parity route               | `docs-app/app/routes/parity.ts`, `docs-app/app/controllers/parity.ts`                                                                                 | `?motion=`. The parity comparison passes `motion=none`, so no screenshot catches a motion.                                                         |
| The guide's own CSS            | `docs-app/app/styles/app.css`                                                                                                                         | Its transitions use the tokens.                                                                                                                    |

Each of these component pages gets a "Motion" section. It names the motion, the tokens, what each
level shows, and a live example. Its existing lines about `prefers-reduced-motion` change to
point to the setting (`skeleton.md:97`, `spinner.md:126`, `sonner.md:219`, `tab-bar.md:183`,
`pull-to-refresh.md:131`, `marker.md:86`).

- Shells: `app-shell`, `split-view`, `inspector`, `sidebar`, `navigation-stack`,
  `navigation-bar`, `tab-bar`, `sheet`, `pull-to-refresh`, `title-bar`, `toolbar`, and
  `getting-started/materials.md`.
- Surfaces: `dialog`, `alert-dialog`, `drawer`, `popover`, `hover-card`, `tooltip`,
  `dropdown-menu`, `context-menu`, `menubar`, `select`, `combobox`, `navigation-menu`, `sonner`,
  `toast`.
- In place: `accordion`, `collapsible`, `trace`, `tabs`, `code-block`.
- Press and value: `button`, `toggle`, `toggle-group`, `switch`, `progress`, `input-otp`.
- Endless, scroll, pointer: `skeleton`, `spinner`, `marker`, `message-scroller`, `carousel`,
  `chart`, `scene`.
- Primitives: `presence` (`@keepMounted`), `zoetrope`, `scroller`, `drawer`, `toast`.
- Shells section: `docs-app/app/templates/shells/index.md` gets one paragraph and a link.
  `shells/pwa.md` gets a "Motion" setting beside "Reduce transparency".

### 6.2 The Joinery site (`docs/site/`, hand-written)

| File                           | Change                                                                                                                                                                                                                                                                                                                                                                                                                                |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `docs/site/index.html`         | A head script sets `data-jn-motion` before the first paint (beside the scheme script at line 39). A motion toggle goes in the header beside the dark toggle. A new `#motion` section shows a press, a dialog, a sheet and a set change, in Joinery's markup, with the snippet for `data-jn-motion` and for `<MotionControl>`. The `#shells` text says that the shells obey the level. The `#theming` section lists the motion tokens. |
| `docs/site/shells.html`        | The same head script and toggle. Each frame gets `&motion=<level>`.                                                                                                                                                                                                                                                                                                                                                                   |
| `docs/site/site.js`            | It stores the choice under `joinery-motion`. It sets the attribute. It writes `&motion=` in each frame address, as it writes `material=glass`. It does the press and the open and close of the `#motion` demos.                                                                                                                                                                                                                       |
| `docs/site/site.css`           | The transitions at lines 415 and 577 use the tokens. The `reduce` query at line 621 goes. The header keeps its 12 px blur, because it does not move.                                                                                                                                                                                                                                                                                  |
| `scripts/site-css.mjs`         | No change. `motion.css` is in `joinery.css`.                                                                                                                                                                                                                                                                                                                                                                                          |
| `scripts/site.test.mjs`        | New checks: both pages have the head script and the toggle, the `#motion` section names each level and each named motion, and no site rule has a `prefers-reduced-motion` query.                                                                                                                                                                                                                                                      |
| `scripts/site-screenshots.mjs` | It passes `motion=none`, so each picture shows the end state.                                                                                                                                                                                                                                                                                                                                                                         |

The site and the guide are on one origin (`ember-workbench.dev/joinery/`). They share the key
`joinery-motion`, so one choice applies to the two.

### 6.3 The Joinery card of `joegaudet.github.io` (no pull request from this plan)

The Joinery page there is the card `#ember-joinery` of the hub page. List of changes:

| File                                                                      | Change                                                                                                                                                                                                                                                      |
| ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ember-workbench/index.html`                                              | A head script reads `joinery-motion` and sets `data-jn-motion` on `<html>`. A motion toggle goes in the bar beside the theme toggle. The card `#ember-joinery` (line 805) says that Joinery has one motion setting, with a link to the guide's Motion page. |
| `ember-workbench/site.css`                                                | `scroll-behavior: smooth` (line 119), the shelf hover (line 478) and the card hover (line 754) use the level. The `reduce` query (lines 967 to 980) becomes rules on `[data-jn-motion]`, with the media query as the default.                               |
| `ember-workbench/workbench-sites.js` or a new `ember-workbench/motion.js` | The toggle's code: read, store, set the attribute. No dependency.                                                                                                                                                                                           |
| `ember-workbench/BRAND.md`                                                | One rule: each Workbench site obeys the motion level and shows the toggle.                                                                                                                                                                                  |
| `ember-workbench/_tree/joinery-parts.css`                                 | Build it again from the Joinery release that has `motion.css` (`_tree/joinery.mjs`).                                                                                                                                                                        |
| `_tests/`                                                                 | A test that the hub page has the head script, the toggle, and no `prefers-reduced-motion` query without the attribute rule.                                                                                                                                 |

## 7. Work packages

Each package is one pull request and one agent session. "DoD" is the rule "a component ships
whole" from `CLAUDE.md`: harness, tests with the harness that end in an axe audit and cover the
keyboard pattern, guide page with tested examples, parity map, changeset. Each package also adds
its `motion/map/<component>.json` (after package 3) and updates `docs/site/` when the site shows
the part. Each package runs the gate from `CONTRIBUTING.md`.

Parallel groups: packages with the same letter can run at the same time. A group starts when the
group before it is merged, unless the "After" column says other.

| #   | Package                                     | Scope (files)                                                                                                                                                                                                                                                                                                       | Tests to write first                                                                                                                                                                                                                          | DoD                                                                                       | Changeset                                                                                                      | Risk                                                                                         | After                                 | Group |
| --- | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- | ------------------------------------- | ----- |
| 0   | Record the plan and the decisions           | `docs/prd/<date>-motion/index.html` (skillsaw), two ADR pages: the level attribute, and the ports keep upstream's shapes. `docs/tree.json`. Remove `docs/plans/motion.md`.                                                                                                                                          | `npx @skillsaw/cli prd check`.                                                                                                                                                                                                                | The page builds. The knowledge base lists it.                                             | None.                                                                                                          | Low.                                                                                         | Owner's answers to the open questions | A     |
| 1   | Tokens, levels and the script API           | `packages/ember/src/css/motion.css`, `packages/ember/build-css.mjs`, `packages/primitives/src/motion.ts`, `packages/test-support/src/motion.ts`, barrels.                                                                                                                                                           | `scripts/build-css.test.mjs`: tokens in each style, nothing outside the layer. `test-app/tests/integration/primitives/motion-test.gts`: system default, choice, ceiling, storage, hidden document, `motionLevel` on a subtree, `setupMotion`. | Primitive page `primitives/motion.md` with tested examples. Reference lists the module.   | `@ember-joinery/ember`, `@ember-joinery/primitives`, `@ember-joinery/test-support`: minor.                     | Low. No component changes.                                                                   | —                                     | A     |
| 2   | `<Motion>`, `<MotionControl>` and the guide | `packages/ember/src/components/motion.gts`, `motion.css` part, harness `packages/test-support/src/motion.ts`, `getting-started/motion.md`, `components/motion.md`, examples `motion-levels`, `motion-control`, the header toggle, the `Example` switcher, `?motion=` on the parity route, `parity/map/motion.json`. | Harness tests: three items, keyboard (radio group pattern), the source text, axe. `docs-app/tests/examples/motion-*-test.gts`. Parity route test for `?motion=`.                                                                              | Full DoD. CLI registry test and copy command.                                             | `@ember-joinery/ember`, `@ember-joinery/test-support`: minor.                                                  | Low.                                                                                         | 1                                     | B     |
| 3   | Measurement, report-only                    | `scripts/motion-report.mjs`, `scripts/motion.test.mjs`, `motion/map/` (schema and 3 maps: `button`, `dialog`, `sheet`), `motion/baseline.json`, `package.json` (`motion`), `.github/workflows/ci.yml` (`motion` job, report-only), `CONTRIBUTING.md` ("Motion").                                                    | `scripts/motion.test.mjs`: a fixture page with a `height` animation fails `no-layout`; a fixture with a late start fails the first-frame check; a good fixture passes.                                                                        | The script writes the report for the 3 maps. CI uploads it.                               | None (no package changes).                                                                                     | Medium: trace parsing. No product risk.                                                      | 1                                     | B     |
| 4   | Endless motion obeys the level              | `motion.css` rules for `Skeleton`, `Spinner`, `InputOTP` caret, `Marker`, toast loading icon. Harness `motion` field in `skeleton.ts`, `spinner.ts`, `input-otp.ts`, `marker.ts`.                                                                                                                                   | For each: at `reduced` and `none`, the harness says the animation is paused. `skeleton.ts:24` already has `pulses`.                                                                                                                           | Guide "Motion" sections of the 5 pages. Maps.                                             | `@ember-joinery/ember`, `@ember-joinery/test-support`: patch.                                                  | Low. Highest value for a device with reduced motion.                                         | 1                                     | B     |
| 5   | One press motion                            | `motion.css` (`jn-motion-press`), `button.gts`, `toggle.gts`, `toggle-group.gts`, `tabs.gts`, `tab-bar.gts`, `sidebar.gts` (menu button), `title-bar.gts`, `toolbar.gts`, `pagination.gts`. Replace `transition-all` for these parts.                                                                               | Harness: `press()` holds the pointer; the test reads `scale` 0.9 at `full` and 1 at `reduced`. One test loops over each pressable harness. `motion-press` example test.                                                                       | Guide sections. Maps. `docs/site` `#motion` press demo.                                   | `@ember-joinery/ember`: minor.                                                                                 | Low to medium: it replaces upstream's 1 px press (open question 2).                          | 2, 3                                  | C     |
| 6   | Popups                                      | `motion.css` rules for `Popover`, `HoverCard`, `Tooltip`, `DropdownMenu`, `ContextMenu`, `Menubar`, `Select`, `Combobox`: tokens, `transform-origin` from the anchor side, calm close. `-private/popper.gts`, `-private/menu.gts` for `beginMotion`. Translucent menus: the blur goes on a still layer.             | Harness `motion.properties` for each: compositor only. First frame count from the report. Level tests.                                                                                                                                        | Guide sections of 8 pages. Maps.                                                          | `@ember-joinery/ember`, `@ember-joinery/primitives`: minor.                                                    | Medium: 8 components share 2 private files. Both anchor modes (`pnpm test:anchor-fallback`). | 2, 3                                  | C     |
| 7   | Modal surfaces                              | `Dialog`, `AlertDialog`, `Sheet`, `Drawer`: `presence.gts` (`@keepMounted`), `-private/dialog.gts`, `sheet.css`, `drawer.css`, `vaul.css` (`will-change` for the motion only), overlay blur on a still element, `full` curve for a full-screen sheet.                                                               | Presence tests for `@keepMounted`: focus, `inert`, axe while closed. Report: first frame at most 1 frame, no layout. Level tests.                                                                                                             | Guide sections of 4 pages and `primitives/presence.md`. Maps. `docs/site` demos.          | `@ember-joinery/ember`, `@ember-joinery/primitives`: minor.                                                    | High: focus trap, scroll lock and `hide-others` depend on mount.                             | 6                                     | D     |
| 8   | Disclosure                                  | `Accordion`, `Collapsible`, `Trace`, `Sidebar` group label: a bounded layout (`contain`) or a clip reveal. See open question 3.                                                                                                                                                                                     | Report with `"layout": "bounded"`. Keyboard tests stay green. Level tests.                                                                                                                                                                    | Guide sections. Maps.                                                                     | `@ember-joinery/ember`, `@ember-joinery/primitives`: patch.                                                    | Medium: it differs from upstream's keyframes.                                                | 3                                     | C     |
| 9   | Selection and value                         | `Tabs` (cross-fade of the content, the line as a shared element), `Switch`, `Checkbox`, `Progress`, `Slider`, `Badge`, fields: named transition properties in place of `transition-all`.                                                                                                                            | Harness `motion.properties`. `tabs` test: the new panel fades, the old one goes at the end.                                                                                                                                                   | Guide sections. Maps.                                                                     | `@ember-joinery/ember`: patch.                                                                                 | Low.                                                                                         | 3                                     | C     |
| 10  | Scroll fades without a mask                 | `message-scroller.css`, `code-block.css`, `attachment.css`: a gradient overlay in place of `scroll-fade-*`. `shadcn.css` does not change. The guide examples that use `scroll-fade-y` keep it, with a note.                                                                                                         | Static-fault check: no `mask-image` on these scroll boxes. Parity for the three components.                                                                                                                                                   | Guide notes. Maps.                                                                        | `@ember-joinery/ember`, `@ember-joinery/code-block`: patch.                                                    | Medium: parity pixels at the fade. An overlay needs the surface colour.                      | 3                                     | C     |
| 11  | Toaster                                     | `sonner.css`, `toaster.gts`, `packages/primitives/src/toast/`: no `height` transition, tokens, the level in place of its own query.                                                                                                                                                                                 | Toaster harness: stack, swipe, level. Report.                                                                                                                                                                                                 | Guide sections of `sonner.md`, `toast.md`. Map.                                           | `@ember-joinery/ember`, `@ember-joinery/primitives`: patch.                                                    | Medium: a third-party port.                                                                  | 3                                     | C     |
| 12  | `SplitView`, `Inspector`, `Sidebar`         | `split-view.*`, `inspector.*`, `sidebar.*`: slide by `translate`, one layout at the start, the blur on a still element, pane mounted, size re-read on a timer.                                                                                                                                                      | Harness: open and close at each level. Report: no layout in the motion. The `resize` timer test with a hidden document.                                                                                                                       | Guide sections of 3 pages. Maps. The guide shells iPadOS, macOS and web pass their tests. | `@ember-joinery/ember`: minor.                                                                                 | High: the `Sidebar` is a port and many blocks use it.                                        | 7                                     | E     |
| 13  | `TabBar`, `NavigationBar`, `PullToRefresh`  | `tab-bar.*` (minimize by `transform` and `clip-path`), `navigation-bar.css`, `pull-to-refresh.css`: tokens, the level.                                                                                                                                                                                              | Harness level tests. Report for minimize.                                                                                                                                                                                                     | Guide sections of 3 pages. Maps.                                                          | `@ember-joinery/ember`: patch.                                                                                 | Medium.                                                                                      | 5                                     | D     |
| 14  | `NavigationStack` push and pop              | `navigation-stack.*`: `tap-first` (the motion starts on the tap, with a placeholder block), tokens, `motionLevel`, a motion that tests can run.                                                                                                                                                                     | `test-app/tests/application/navigation-stack-test.gts`: a slow model; the page moves before the model resolves. Level tests.                                                                                                                  | Guide section and a new example `navigation-stack-placeholder`. Map.                      | `@ember-joinery/ember`: minor (a new block).                                                                   | High: router timing and view transitions.                                                    | 3                                     | D     |
| 15  | Materials rule                              | `materials.css`: a moving glass element drops its blur for the time of the motion (`[data-motion-running]`), fixed radii.                                                                                                                                                                                           | Static-fault check on each glass shell example. `test-app/tests/integration/materials-test.gts`.                                                                                                                                              | `getting-started/materials.md`.                                                           | `@ember-joinery/ember`: patch.                                                                                 | Medium: a visible change at the start and the end of a motion.                               | 7                                     | E     |
| 16  | Device shell                                | The files of PR #60 after it merges: `shell-toolbar.*`, `app-shell.*`, `system-rail.ts`: grow by `clip-path`, surfaces mounted, Set with the index, `keep`, no clone during a motion, a 30 frames a second canvas loop that stops when hidden.                                                                      | Report for rail, sheet, take-over, modal, menu, context menu, splash. Harness level tests. Frame report from the folding iPhone in the pull request.                                                                                          | Full DoD for the shell toolbar. Guide `app-shell.md`, `primitives/system-rail.md`. Maps.  | `@ember-joinery/ember`, `@ember-joinery/primitives`: minor.                                                    | High. It needs PR #60.                                                                       | PR #60, 5, 7                          | F     |
| 17  | Script-driven motion reads the level        | `packages/carousel/src/`, `packages/chart/src/-private/cartesian.ts`, `packages/scene/src/`, `zoetrope.gts`, `scroller.gts`, `message-scroller/state.ts`, `chat/message-animated.gts`, `select.gts` (the 50 ms interval).                                                                                           | For each: at `none` the script sets no transition and scrolls at once. Scene: the loop stops when the canvas is not visible.                                                                                                                  | Guide sections. Maps.                                                                     | `@ember-joinery/carousel`, `@ember-joinery/chart`, `@ember-joinery/scene`, `@ember-joinery/primitives`: patch. | Medium: 4 packages.                                                                          | 1                                     | C     |
| 18  | `NavigationMenu`                            | `navigation-menu.*`: the positioner moves by `translate`, tokens.                                                                                                                                                                                                                                                   | Report. Keyboard tests stay green.                                                                                                                                                                                                            | Guide section. Map.                                                                       | `@ember-joinery/ember`, `@ember-joinery/primitives`: patch.                                                    | Medium.                                                                                      | 6                                     | D     |
| 19  | The Joinery site                            | `docs/site/index.html`, `shells.html`, `site.js`, `site.css`, `scripts/site.test.mjs`, `scripts/site-screenshots.mjs`.                                                                                                                                                                                              | The new checks of `scripts/site.test.mjs` (section 6.2).                                                                                                                                                                                      | The site test passes.                                                                     | None.                                                                                                          | Low.                                                                                         | 5, 7                                  | E     |
| 20  | Sweep and hard gate                         | The guide shell examples (`docs-app/app/examples/ios-*`, `ipados-*`, `macos-*`, `web-*`), the demo (`test-app/app`), the example apps (`examples/ember-pwa` gets the setting). `scripts/motion.test.mjs`: each inventory row has a map. `ci.yml`: the exact checks fail the job. The frame report page (5.4).       | `scripts/motion.test.mjs` fails until each map exists. `pnpm test:examples`.                                                                                                                                                                  | Each shell page has its "Motion" paragraph. The report page works on a phone.             | None, or patch for a fix it finds.                                                                             | Medium: it finds the faults that the other packages missed.                                  | 12 to 18                              | G     |
| 21  | The hub card (other repository)             | The files of section 6.3 in `joegaudet.github.io`.                                                                                                                                                                                                                                                                  | The `_tests/` check of section 6.3.                                                                                                                                                                                                           | The hub tests pass.                                                                       | None.                                                                                                          | Low.                                                                                         | A release with package 1              | G     |

Order by value and risk: 1, 2, 3, 4, 5, then group C (6, 8, 9, 10, 11, 17), then 7, 13, 14, 18,
then 12, 15, 19, then 16, then 20 and 21.

`upstream.json` does not change in any package. No package is a sync.

## 8. Open questions for the owner

1. **Format of the plan.** `CLAUDE.md` forbids a new plan in Markdown. This file is Markdown
   because the task asked for it. Recommendation: accept package 0. It makes the skillsaw PRD
   page and two ADRs, and it removes this file.
2. **Do the ports differ from upstream in motion?** Upstream has a 1 px press and 100 ms fades.
   Recommendation: the ports keep upstream's shapes and take the time, the curve and the level
   from the tokens. The press is Joinery's on each control. Record it as an ADR. The parity
   comparison is of still pictures, so it stays valid.
3. **Disclosure and `no-layout`.** An accordion panel must push the content below. A motion with
   no layout needs a FLIP of each element below, also outside the component. Recommendation:
   allow a "bounded layout" for in-flow disclosure (`Accordion`, `Collapsible`, `Trace`), with
   `contain: layout` on the root and a map entry that says so. Measure it on the phone. Change to
   a clip reveal only if it fails the frame budget.
4. **Default for mount on open.** `@keepMounted` costs DOM and memory for each closed surface.
   Recommendation: the shells and `Sheet` keep their frame mounted by default. `Dialog` and the
   popups stay as they are unless the report shows a late first frame. The argument is public, so
   an app can choose.
5. **Level in the test suites.** With `none`, tests are faster and `Presence` exits at once.
   Recommendation: leave the default as it is. Add `setupMotion(hooks, 'none')` where a module
   wants it. Keep one motion test for each component at `full`.
6. **Names.** `data-jn-motion`, `--motion-*`, `joinery-motion`, `<Motion>`, `<MotionControl>`.
   Recommendation: accept them. They follow `data-jn-material`, `--material-*` and
   `joinery-color-scheme`.
7. **The `full` choice over the system setting.** The plan lets the user choose `full` in the
   app on a system that asks for reduced motion. Recommendation: allow it, only from
   `<MotionControl>` or `setPreference`, and show the source of the level in the control.
8. **`Spinner` at `reduced`.** Recommendation: it turns at `reduced`, because it shows that work
   continues. It stops at `none`, and a text ("Loading") stays for assistive technology.
9. **PR #60.** Recommendation: merge PR #60 with its present motion, then do package 16 on
   `main`. The other option is to hold PR #60 until packages 1, 5 and 7 are merged and to build
   the device shell on them. The second option gives a better first release and a longer wait.
10. **Time budgets in CI.** Recommendation: the exact checks are a hard gate after package 20.
    The time checks stay a warning, with the baseline file. A person runs the phone report for
    each shell package.
11. **Curves.** The `linear()` values in this plan come from a spring formula, not from the
    prototype. Recommendation: copy the prototype's curves into package 1 if they exist as
    `linear()`, and tune on the device.
