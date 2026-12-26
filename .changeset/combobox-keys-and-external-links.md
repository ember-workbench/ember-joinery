---
'@ember-joinery/primitives': patch
---

`Combobox`: the keys of an input method, such as the Enter that ends a composition, no longer choose an item. Backspace removes the last chip also when `@isItemEqualToValue` says that a copy is the same item. Backspace or Delete on a chip moves focus to the chip that takes its place; before, focus was lost. A shortcut such as Cmd+R on a closed trigger no longer chooses an item. `properLinks` leaves a link with `external` beside other words in its `rel` to the browser, and takes a link to the root URL with query params. `Command`: a search with a Turkish `İ`, such as `İii`, no longer stops with an error.
