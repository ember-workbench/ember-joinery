# Charts

`@ember-joinery/chart` draws shadcn's charts as declarative Glimmer SVG on `d3-scale` and
`d3-shape`. Its API has the shape of recharts' API. It has area, bar, line, pie, radar and radial
charts. It also has a tooltip, a legend and a config that maps each series to a `--chart-N`
colour. The package is an add-on, so apps that draw no charts do not install d3.

<SectionList @section="charts" />
