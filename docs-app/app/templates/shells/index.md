# Shells

A shell is a full application layout: the frame, the navigation and the place for each screen.
Shells are Joinery's own. shadcn/ui has blocks, but no application shells.

No package exports the shells. Copy a shell's files into your app from its Template tab, as you do
with a [block](/blocks/index.md). Each shell uses Joinery's components:
[App Shell](/components/app-shell.md), [Page](/components/page.md),
[Toolbar](/components/toolbar.md), [Sidebar](/components/sidebar.md),
[Split View](/components/split-view.md), [Inspector](/components/inspector.md),
[Title Bar](/components/title-bar.md), [Status Bar](/components/status-bar.md),
[Window Frame](/components/window-frame.md), [Navigation Stack](/components/navigation-stack.md),
[Navigation Bar](/components/navigation-bar.md), [Tab Bar](/components/tab-bar.md) and
[Pull To Refresh](/components/pull-to-refresh.md).

## What each shell gives you

- **A phone layout.** Each shell works at 375px. Its page says which phone mode it uses. The mode is
  a drawer for the navigation, or a tab bar with one screen at a time. Pick 375 above a preview to
  see the phone layout.
- **Glass.** The bars and panes are [materials](/getting-started/materials.md). They are opaque
  until your app sets `data-jn-material="glass"` on its root. Press Glass above a preview to see
  the glass.
- **Right to left.** Each shell uses logical sides. Its test runs right to left. Press RTL
  above a preview.
- **Tests.** Each shell has a test with harnesses and an axe audit. Copy the test with the
  shell (its Test tab).
- **Your theme.** A shell uses the theme's tokens only. The macOS, iPadOS and iOS shells have
  the structure of those platforms' apps, not their look. They have no platform fonts, icons or
  colours.

## Choose a shell

Start from the kind of app, then the kind of screen.

### Web

For web SaaS apps. Take one navigation frame. Then add screens from the other rows.

| Shell                                           | Use it for                                                 | Phone mode        |
| ----------------------------------------------- | ---------------------------------------------------------- | ----------------- |
| [Sidebar](/shells/web-sidebar.md)               | The usual SaaS frame: a sidebar the full height            | Drawer            |
| [Header Sidebar](/shells/web-header-sidebar.md) | A header across the top, with search, over the sidebar     | Drawer            |
| [Stacked](/shells/web-stacked.md)               | Top navigation only, for an app with few sections          | Drawer            |
| [Mixed](/shells/web-mixed.md)                   | Sections at the top, each with its pages at the side       | Tab bar and stack |
| [Rail](/shells/web-rail.md)                     | Several apps in one: an icon rail and a second sidebar     | Tab bar and stack |
| [List Detail](/shells/web-list-detail.md)       | A list and the selected record                             | Stack             |
| [Mail](/shells/web-mail.md)                     | Three columns: folders, a list and a message               | Stack             |
| [Aside](/shells/web-aside.md)                   | A table with an inspector for the selected row             | Drawer and sheet  |
| [Chat](/shells/web-chat.md)                     | Channels, a conversation and a thread                      | Tab bar and stack |
| [Settings](/shells/web-settings.md)             | Settings with sub-navigation and annotated sections        | Stack             |
| [Auth Split](/shells/web-auth-split.md)         | A sign-in page with a brand panel                          | One column        |
| [Device Shell](/shells/web-device-shell.md)     | An installed app: a rail in the system strip of the device | Floating controls |
| [Onboarding](/shells/web-onboarding.md)         | A flow of steps for a new account                          | One column        |
| [Dashboard](/shells/web-dashboard.md)           | Metrics, a chart and recent activity                       | Drawer            |
| [Canvas](/shells/web-canvas.md)                 | A board or canvas edge to edge, with tools that float      | Sideways scroll   |
| [Docs](/shells/web-docs.md)                     | Documentation: a section tree, an article and its contents | Drawer            |
| [Help Center](/shells/web-help-center.md)       | Search, categories and articles                            | Stack             |

### macOS

Window layouts for [Electron and Tauri](/shells/electron-and-tauri.md) apps, desktop
[PWAs](/shells/pwa.md), and web apps that want a desktop feel.

| Shell                                                 | Use it for                                             | Phone mode  |
| ----------------------------------------------------- | ------------------------------------------------------ | ----------- |
| [Sidebar](/shells/macos-sidebar.md)                   | A source list and its content                          | Stack       |
| [Three Pane](/shells/macos-three-pane.md)             | A sidebar, a list and a detail, as a mail or notes app | Stack       |
| [Inspector](/shells/macos-inspector.md)               | A document with an inspector at the end                | Sheet       |
| [Settings Tabs](/shells/macos-settings-tabs.md)       | A settings window with tabs in its toolbar             | Full screen |
| [Settings Sidebar](/shells/macos-settings-sidebar.md) | A settings window with a sidebar of panes              | Stack       |
| [Document](/shells/macos-document.md)                 | A document window with a status bar                    | Full screen |

### iPadOS

Tablet layouts for PWAs.

| Shell                                          | Use it for                                               | Phone mode        |
| ---------------------------------------------- | -------------------------------------------------------- | ----------------- |
| [Split Two](/shells/ipados-split-two.md)       | Two columns: a sidebar and a detail                      | Stack             |
| [Split Three](/shells/ipados-split-three.md)   | Three columns, with the tile, overlay and displace modes | Stack             |
| [Tabs Sidebar](/shells/ipados-tabs-sidebar.md) | A tab bar at the top that becomes a sidebar              | Tab bar and stack |
| [Inspector](/shells/ipados-inspector.md)       | A canvas with an inspector                               | Sheet             |

### iOS

Phone layouts for PWAs. Each is the phone layout at every width.

| Shell                               | Use it for                                               |
| ----------------------------------- | -------------------------------------------------------- |
| [Stack](/shells/ios-stack.md)       | Screens that push and pop, with a large title            |
| [Tabs](/shells/ios-tabs.md)         | Top-level sections in a tab bar, each with its own stack |
| [Toolbar](/shells/ios-toolbar.md)   | One screen with its actions in a bar at the bottom       |
| [List](/shells/ios-list.md)         | A list with pull to refresh                              |
| [Settings](/shells/ios-settings.md) | Grouped rows of settings                                 |
| [Sheet](/shells/ios-sheet.md)       | A sheet with a medium and a large detent                 |

## Guides

- [PWA](/shells/pwa.md): safe areas, standalone mode, the manifest and the title bar of an
  installed app.
- [Electron And Tauri](/shells/electron-and-tauri.md): a hidden title bar, the drag region and
  the window's own vibrancy.
- [Native Overlays](/shells/native-overlays.md): panels, sheets, popovers and menus with
  materials.

## All pages

<SectionList @section="shells" />
