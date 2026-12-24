---
'@ember-joinery/primitives': patch
---

`InputOTP` takes each character that matches a `@pattern` with the `g` flag. Before, it refused some of them. `dataFromEvent` gives `null` for a disabled field with a name that each object inherits, such as `constructor`.
