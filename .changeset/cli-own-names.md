---
'ember-joinery': patch
---

`ember-joinery add` refuses the names `constructor` and `toString` as unknown components. It accepts a path whose first folder starts with two dots, and a `joinery.json` that has no path.
