---
'@ember-joinery/power-calendar': patch
---

A day that the calendar does not have (`2026-02-31`, `2/31/2026`) is no date, not a day of March. Shift and Page Down on February 29 go to February 28 of the next year. `@minRange` and `@maxRange` count the days of the calendar: a change of the clocks, also at midnight, and the time of day do not change the count.
