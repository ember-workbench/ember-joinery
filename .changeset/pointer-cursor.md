---
'@ember-joinery/ember': patch
---

Fix: a part that acts on a click shows the pointer cursor. This applies to a button, a link, a
tab, a toggle, a checkbox, a switch, a select and a summary. Before, these parts showed the
arrow, because Tailwind 4's preflight and the browser give a button the arrow. A disabled part
keeps the arrow, and a style's own cursor (for example `cursor-grab`) still wins.
