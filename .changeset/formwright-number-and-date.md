---
'@ember-joinery/formwright': patch
---

A `number` field keeps what the user types while it says the same number, so `1.05` can be typed: `1.0` does not become `1`. A `date-picker` field shows an invalid `Date` as no date, and does not stop the render.
