---
'@ember-joinery/primitives': patch
---

A `Drawer` that is dragged down from its first snap point now gives `@onDrag` how far toward closed it is, and fades its overlay and its scaled background to match. Before, `@onDrag` got `NaN`. `@onRelease` gets `false` when a fast drag closes a drawer with snap points. Before, it got `true`. When the user lets go at a snap point, the scaled background goes back to its scale. Before, it stayed where the drag left it.
