---
'@ember-joinery/chart': patch
---

A `Bar` obeys its own `@maxBarSize`. A radar chart and a radial bar chart hand the `@class` of their `ChartLegend` to its content. When the data of a chart has fewer rows than before, the arrow keys go to the last row and do not stop.
