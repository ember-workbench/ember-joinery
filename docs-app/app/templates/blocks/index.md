# Blocks

Blocks are whole screens that use Joinery's components. Joinery ports them from
[ui.shadcn.com/blocks](https://ui.shadcn.com/blocks): login, signup, a dashboard with a sidebar,
and settings. They are not in a package. Copy them into your app. The live demo uses them.

Each block is upstream's block, at the commit that Joinery pins: `login-01`, `signup-01`,
`dashboard-01`, and `sidebar-13`, upstream's settings dialog. Each block shows in a frame of its
own, as on ui.shadcn.com, so its breakpoints are the frame's. To see a block on a phone or a
tablet, pick a width above the preview. The blocks use Tailwind's utilities for their layout, as
upstream's do. Thus, an app that copies a block in uses Tailwind (see
[Installation](/getting-started/installation.md)).

<SectionList @section="blocks" />
