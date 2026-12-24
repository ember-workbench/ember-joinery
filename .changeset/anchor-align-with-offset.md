---
'@ember-joinery/primitives': patch
---

An anchored part with an `@alignOffset` now has the correct `data-align` and transform origin with CSS anchor positioning. Before, an offset of more than half of the difference in size between the part and its anchor gave the opposite alignment.
