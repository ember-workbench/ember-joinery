---
'@ember-joinery/ember': patch
---

`CallControls` lists the cameras and microphones again when it gets a new `@stream`. Before, a component that rendered with no stream kept menus with no names, because the browser hides the names until the user allows a device.
