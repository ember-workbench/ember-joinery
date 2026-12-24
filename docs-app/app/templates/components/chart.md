# Chart

Charts drawn as Glimmer SVG, with an API shaped like Recharts. Copy and paste them into your
apps.

<Example @name="chart-demo" @title="Chart" @fullWidth={{true}} />

ui.shadcn.com shows this example in the blue theme (its preview's `theme-blue`), so its bars are
blue there. Here it keeps the default chart colours, `--chart-1` and `--chart-2`. To change them,
see [Theming](#theming).

**Charts** is a collection of chart components that you can copy and paste into your apps.

The charts have a default style. They work with the other components, and you can fully
customize them to fit your project.

[Browse the Charts Library](/charts/index.md).

## Component

shadcn's charts use [Recharts](https://recharts.org/) internally. Joinery's
`@ember-joinery/chart` draws the same charts as declarative Glimmer SVG on `d3-scale` and
`d3-shape`. It has Recharts' parts, arguments and defaults. It also has Recharts' geometry: the
same chart draws the same paths. It puts recharts' class names on what it draws, so shadcn's
chart CSS styles both.

We designed the chart component for composition. **You build your charts from the parts that a
chart yields. You add custom components, such as `ChartTooltipContent`, only when and where you
need them**.

```gts
import { ChartContainer, ChartTooltipContent } from '@ember-joinery/chart'

<template>
  <ChartContainer as |chart|>
    <chart.Series @key="value" @label="Value" @color="var(--chart-1)" />
    <chart.BarChart @data={{data}} as |c|>
      <c.Bar @dataKey="value" />
      <c.ChartTooltip @content={{component ChartTooltipContent}} />
    </chart.BarChart>
  </ChartContainer>
</template>
```

`ChartContainer` yields `Series` and the charts (`AreaChart`, `BarChart`, `LineChart`). A
`chart.Series` declares the label and the colour of one key. Each chart yields its parts: `XAxis`, `YAxis`, `CartesianGrid`, `Area`, `Bar`, `Line`, `ChartTooltip` and
`ChartLegend`. A part draws nothing where you write it. It tells its chart what to draw. The
chart draws everything in Recharts' order (grid, areas, bars, lines, axes, dots, labels). The
order of the parts in your template does not change it.

## Installation

```bash
pnpm add @ember-joinery/chart
```

`npx ember-joinery add` cannot copy the source of an add-on package yet
([Copy components](/getting-started/copy.md)). Install the package.

The chart's styles are in Joinery's CSS (see [Installation](/getting-started/installation.md)),
so there is nothing more to import. The colours are the theme's `--chart-1` to `--chart-5`.
`tokens.css` and every base colour define them, light and dark, each with its own values.
Neutral's colours, in `tokens.css`, are greys. To use the colours that upstream's manual
installation adds, paste them into your CSS, after `tokens.css`. That file is not in a layer, so
this CSS is not in one either:

```css
:root {
  --chart-1: oklch(0.646 0.222 41.116);
  --chart-2: oklch(0.6 0.118 184.704);
  --chart-3: oklch(0.398 0.07 227.392);
  --chart-4: oklch(0.828 0.189 84.429);
  --chart-5: oklch(0.769 0.188 70.08);
}

.dark {
  --chart-1: oklch(0.488 0.243 264.376);
  --chart-2: oklch(0.696 0.17 162.48);
  --chart-3: oklch(0.769 0.188 70.08);
  --chart-4: oklch(0.627 0.265 303.9);
  --chart-5: oklch(0.645 0.246 16.439);
}
```

## Your First Chart

Build your first chart. It is a bar chart with a grid, an axis, a tooltip and a legend.

**First, define your data.** The following data represents the number of desktop and mobile
users for each month.

Your data can be in any shape. It does not have to have the shape of the data below. Use the
`@dataKey` argument to map your data to the chart.

```ts
const chartData = [
  { month: 'January', desktop: 186, mobile: 80 },
  { month: 'February', desktop: 305, mobile: 200 },
  { month: 'March', desktop: 237, mobile: 120 },
  { month: 'April', desktop: 73, mobile: 190 },
  { month: 'May', desktop: 209, mobile: 130 },
  { month: 'June', desktop: 214, mobile: 140 },
]
```

**Declare your series.** A `chart.Series` gives one key of your data its label, its icon and its
colour. Put the human-readable strings and the colour tokens here. Declare the series before the
chart.

```gts
<ChartContainer class="min-h-[200px] w-full" as |chart|>
  <chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
  <chart.Series @key="mobile" @label="Mobile" @color="#60a5fa" />
  …
</ChartContainer>
```

**Build your chart.** Give the `ChartContainer` a height: a `min-h-*`, an `h-*` or an aspect
ratio. The default is `aspect-video`. The chart needs a height to be responsive.

<Example @name="chart-example" @title="Your first chart" />

### Add a Grid

Add a grid to the chart. The chart yields `CartesianGrid`.

```gts
<ChartContainer class="min-h-[200px] w-full" as |chart|>
  <chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
  <chart.Series @key="mobile" @label="Mobile" @color="#60a5fa" />
  <chart.BarChart @accessibilityLayer={{true}} @data={{chartData}} as |c|>
    <c.CartesianGrid @vertical={{false}} />
    <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" @radius={{4}} />
    <c.Bar @dataKey="mobile" @fill="var(--color-mobile)" @radius={{4}} />
  </chart.BarChart>
</ChartContainer>
```

<Example @name="chart-example-grid" @title="Add a grid" />

### Add an Axis

To add an x-axis to the chart, use the `XAxis` part.

```gts
<c.XAxis
  @dataKey="month"
  @tickLine={{false}}
  @tickMargin={{10}}
  @axisLine={{false}}
  @tickFormatter={{monthAbbr}}
/>
```

where `const monthAbbr = (value: string) => value.slice(0, 3)`.

<Example @name="chart-example-axis" @title="Add an axis" />

### Add Tooltip

So far, the chart uses only its own parts. Their default look comes from some customization in
the chart's CSS.

To add a tooltip, use the `ChartTooltip` part and the `ChartTooltipContent` component.
`@content` takes the component, with any of its arguments curried in:

```gts
import { ChartTooltipContent } from '@ember-joinery/chart'

<c.ChartTooltip @content={{component ChartTooltipContent}} />
```

<Example @name="chart-example-tooltip" @title="Add a tooltip" />

Hover to see the tooltips. The tooltip needs only two components.

### Add Legend

Do the same for the legend. Use the `ChartLegend` part and the `ChartLegendContent` component.

```gts
import { ChartLegendContent } from '@ember-joinery/chart'

<c.ChartLegend @content={{component ChartLegendContent}} />
```

<Example @name="chart-example-legend" @title="Add a legend" />

You have built your first chart. Next, read these sections:

- [Themes and Colors](#theming)
- [Tooltip](#tooltip)
- [Legend](#legend)

## Chart Series

A `chart.Series` declares the labels, icons and colors of one key of the chart. It draws
nothing. The chart data stays separate from it.

```gts
import { hash } from '@ember/helper'
import { Monitor } from 'lucide'

<ChartContainer as |chart|>
  {{! A color like 'hsl(220, 98%, 61%)' or 'var(--color-name)' }}
  <chart.Series @key="desktop" @label="Desktop" @icon={{Monitor}} @color="#2563eb" />
  {{! OR a theme object with 'light' and 'dark' keys }}
  <chart.Series @key="mobile" @label="Mobile" @theme={{hash light="#2563eb" dark="#dc2626"}} />
  …
</ChartContainer>
```

An `@icon` is a `lucide` icon (as `<Icon>` takes it) or a component of your own. A key can be the
data key of a series or a category of a pie (`chrome`, `safari`). Declare the series before the
chart: the chart reads them after they are declared.

### The chart config (upstream shape)

shadcn's `ChartContainer` takes a `config` object, and Joinery's takes it as `@config`. Use it to
share the config and its colour tokens between charts, or when the config comes from your data.

```ts
import { Monitor } from 'lucide'
import type { ChartConfig } from '@ember-joinery/chart'

const chartConfig = {
  desktop: {
    label: 'Desktop',
    icon: Monitor,
    // A color like 'hsl(220, 98%, 61%)' or 'var(--color-name)'
    color: '#2563eb',
    // OR a theme object with 'light' and 'dark' keys
    theme: {
      light: '#2563eb',
      dark: '#dc2626',
    },
  },
} satisfies ChartConfig
```

```gts
<ChartContainer @config={{chartConfig}} class="min-h-[200px] w-full" as |chart|>
  <chart.BarChart @data={{chartData}} as |c|>
    <c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
  </chart.BarChart>
</ChartContainer>
```

You can give `@config` and `chart.Series` together. A declaration then replaces the whole entry of
its key. The other entries of `@config` stay.

## Theming

Charts have built-in support for theming. You can use css variables (recommended) or color
values in any color format, such as hex, hsl or oklch.

### CSS Variables

Define your colors in your css file:

```css
:root {
  --chart-1: oklch(0.646 0.222 41.116);
  --chart-2: oklch(0.6 0.118 184.704);
}

.dark {
  --chart-1: oklch(0.488 0.243 264.376);
  --chart-2: oklch(0.696 0.17 162.48);
}
```

Then give the color to each series:

```gts
<chart.Series @key="desktop" @label="Desktop" @color="var(--chart-1)" />
<chart.Series @key="mobile" @label="Mobile" @color="var(--chart-2)" />
```

### hex, hsl or oklch

You can also give the colors directly to the series. Use the color format you prefer.

```gts
<chart.Series @key="desktop" @label="Desktop" @color="#2563eb" />
<chart.Series @key="mobile" @label="Mobile" @color="hsl(220, 98%, 61%)" />
<chart.Series @key="tablet" @label="Tablet" @color="oklch(0.5 0.2 240)" />
<chart.Series @key="laptop" @label="Laptop" @color="var(--chart-2)" />
```

### Using Colors

To use the theme colors in your chart, reference the colors with the format `var(--color-KEY)`.
`ChartContainer` sets one CSS variable for each series (or config entry) with a colour.

In the chart's parts:

```gts
<c.Bar @dataKey="desktop" @fill="var(--color-desktop)" />
```

In the chart's data:

```ts
const chartData = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
]
```

With Tailwind:

```gts
<line.LabelList @class="fill-(--color-desktop)" />
```

## Tooltip

A chart tooltip contains a label, name, indicator and value. You can use a combination of these
to customize your tooltip.

<Example @name="chart-tooltip" @title="Tooltip" />

You can show or hide any of these with the `@hideLabel` and `@hideIndicator` arguments. You can
customize the indicator style with the `@indicator` argument.

Use `@labelKey` and `@nameKey` to use a custom key for the tooltip label and name.

Chart has the `ChartTooltip` part and the `ChartTooltipContent` component. You can use
these two to add custom tooltips to your chart.

```gts
import { ChartTooltipContent } from '@ember-joinery/chart'

<c.ChartTooltip @content={{component ChartTooltipContent}} />
```

### Arguments

Use the following arguments to customize the tooltip. Curry them into its `@content`:
`@content={{component ChartTooltipContent indicator="line"}}`.

| Argument         | Type                          | Description                                  |
| ---------------- | ----------------------------- | -------------------------------------------- |
| `@labelKey`      | `string`                      | The config or data key to use for the label. |
| `@nameKey`       | `string`                      | The config or data key to use for the name.  |
| `@indicator`     | `"dot"`, `"line"`, `"dashed"` | The indicator style for the tooltip.         |
| `@hideLabel`     | `boolean`                     | Whether to hide the label.                   |
| `@hideIndicator` | `boolean`                     | Whether to hide the indicator.               |

### Colors

The tooltip takes its colors from the series.

### Custom

To use a custom key for tooltip label and names, use the `@labelKey` and `@nameKey` arguments.

```ts
const chartData = [
  { browser: 'chrome', visitors: 187, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
]
```

```gts
<chart.Series @key="visitors" @label="Total Visitors" />
<chart.Series @key="chrome" @label="Chrome" @color="var(--chart-1)" />
<chart.Series @key="safari" @label="Safari" @color="var(--chart-2)" />
```

```gts
<c.ChartTooltip
  @content={{component ChartTooltipContent labelKey="visitors" nameKey="browser"}}
/>
```

This will use `Total Visitors` for label and `Chrome` and `Safari` for the tooltip names.

## Legend

You can use the `ChartLegend` part and the `ChartLegendContent` component to add a legend to your
chart.

```gts
import { ChartLegendContent } from '@ember-joinery/chart'

<c.ChartLegend @content={{component ChartLegendContent}} />
```

### Colors

The legend takes its colors from the series.

### Custom

To use a custom key for legend names, use the `@nameKey` argument.

```ts
const chartData = [
  { browser: 'chrome', visitors: 187, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
]
```

```gts
<chart.Series @key="chrome" @label="Chrome" @color="var(--chart-1)" />
<chart.Series @key="safari" @label="Safari" @color="var(--chart-2)" />
```

```gts
<c.ChartLegend @content={{component ChartLegendContent nameKey="browser"}} />
```

This will use `Chrome` and `Safari` for the legend names.

## Accessibility

You can turn on the `@accessibilityLayer` argument to add an accessible layer to your chart. As
in Recharts 3, it is on unless you turn it off.

This argument adds keyboard access and screen reader support to your charts.

```gts
<chart.LineChart @accessibilityLayer={{true}} />
```

- With the accessibility layer, the chart's `<svg>` has the `application` role and takes focus.
  The arrow keys read it row by row through the tooltip, as Recharts' does (see
  [Keyboard interactions](#keyboard-interactions)). Give it a `@title` (and a `@desc`) to name
  it for a screen reader.
- The axes' labels keep Recharts 3's `#666`. shadcn's CSS greys `.recharts-cartesian-axis-tick
text`, where Recharts 2 drew the labels. Recharts 3 draws them in
  `.recharts-cartesian-axis-tick-label`, so they are `#666` on ui.shadcn.com too, as here.
- The tooltip glides from row to row (`transform 400ms ease`) unless the user prefers reduced
  motion. Recharts' tooltip does the same by default. `@isAnimationActive` on the `ChartTooltip`
  is `"auto"` by default. Set it to `true` to always glide, or to `false` to never glide.
- A chart shows its data as a picture. Where the numbers matter, show them as text or a table
  beside it too.

## RTL

Joinery's charts take the page's direction for their tooltip and legend. A chart's x-axis runs
left to right unless you reverse it. Upstream's right-to-left example reverses it
(`<c.XAxis @reversed={{true}} />`). The arrow keys then follow the axis.

<Example @name="chart-rtl" @title="RTL" @dir="rtl" />

## API Reference

### ChartContainer

The box a chart draws in, and its colours.

| Argument            | Type                | Default     | What it does                                                 |
| ------------------- | ------------------- | ----------- | ------------------------------------------------------------ |
| `@config`           | `ChartConfig`       |             | The labels, icons and colours of the keys (upstream shape)   |
| `@id`               | `string`            | a new one   | Its id, in `data-chart`                                      |
| `@name`             | `string`            |             | Its name, for `ChartHarness` (`data-test-jn-name`)           |
| `@initialDimension` | `{ width, height }` | `320 × 200` | The size the chart draws at before the container is measured |

It takes attributes on its element, `class` and `style` included. It yields `Series`,
`AreaChart`, `BarChart`, `LineChart`, `PieChart`, `RadarChart` and `RadialBarChart`. It gives each
chart the config and the initial size. The config is `@config` with the entry of each `Series`.
It writes the colour style after its block. The polar charts, `RadarChart` and `RadialBarChart`, and their parts
are on [Radar Charts](/charts/radar.md#api-reference) and
[Radial Charts](/charts/radial.md#api-reference).

### Series

`chart.Series` declares one key of the config. It draws nothing.

| Argument | Type                      | Default | What it does                                   |
| -------- | ------------------------- | ------- | ---------------------------------------------- |
| `@key`   | `string`                  |         | The key: a data key, or a category of a pie    |
| `@label` | `string`                  |         | The label that the tooltip and the legend show |
| `@color` | `string`                  |         | The colour, as `--color-<key>`                 |
| `@theme` | `{ light, dark }`         |         | A colour for each theme, in place of `@color`  |
| `@icon`  | `IconNode` or a component |         | The icon that the tooltip and the legend show  |

### AreaChart, BarChart, LineChart

Recharts' charts. Each fills the container and follows its size, or draws at `@width` and
`@height` when you give both.

| Argument              | Type                            | Default        | What it does                                                     |
| --------------------- | ------------------------------- | -------------- | ---------------------------------------------------------------- |
| `@data`               | `object[]`                      |                | The rows to draw                                                 |
| `@margin`             | `{ top, right, bottom, left }`  | 5 on each side | The space around the plot area; a side left out of a margin is 0 |
| `@layout`             | `"horizontal"`, `"vertical"`    | `"horizontal"` | Categories along x, or down y                                    |
| `@stackOffset`        | `"none"`, `"expand"`, `"sign"`… | `"none"`       | How series with a `@stackId` stack (`expand` stacks to 100%)     |
| `@barCategoryGap`     | `number`, `string`              | `"10%"`        | The space at each side of a band of bars                         |
| `@barGap`             | `number`, `string`              | `4`            | The space between bars in a band                                 |
| `@barSize`            | `number`                        |                | Every bar's width                                                |
| `@accessibilityLayer` | `boolean`                       | `true`         | Keyboard access and the `application` role                       |
| `@width`, `@height`   | `number`                        |                | A fixed size                                                     |
| `@title`, `@desc`     | `string`                        |                | The svg's `<title>` and `<desc>`                                 |

The chart's block renders inside its `<svg>`. Thus it can also hold the `<defs>` (gradients) that
its series fill with, as in the [gradient area chart](/charts/area.md).

### The parts

Each chart yields its parts, with Recharts' arguments and defaults:

| Part              | What it draws                                                                                                                                 |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `c.XAxis`         | The x-axis: `@dataKey`, `@type`, `@tickLine`, `@axisLine`, `@tickMargin`, `@tickFormatter`, `@minTickGap`, `@interval`, `@reversed`, `@hide`… |
| `c.YAxis`         | The y-axis: as `XAxis`, with `@width` (60), `@tickCount` (5) and `@domain` (`[0, "auto"]`). Without one, the chart lays out a hidden one      |
| `c.CartesianGrid` | Grid lines at the axes' ticks: `@horizontal`, `@vertical`, `@stroke`, `@strokeDasharray`                                                      |
| `c.Area`          | An area: `@dataKey`, `@type` (`linear`, `natural`, `monotone`, `step`…), `@fill`, `@fillOpacity`, `@stroke`, `@stackId`, `@dot`, `@activeDot` |
| `c.Line`          | A line: `@dataKey`, `@type`, `@stroke`, `@strokeWidth`, `@dot` (a circle at each point, or a component), `@activeDot`                         |
| `c.Bar`           | A bar per row: `@dataKey`, `@fill`, `@radius`, `@stackId`, `@barSize`, `@shape`                                                               |
| `c.ChartTooltip`  | The tooltip: `@content` (a component), `@cursor`, `@defaultIndex`, `@labelFormatter`, `@labelClassName`, `@formatter`                         |
| `c.ChartLegend`   | The legend: `@content` (a component), `@verticalAlign`, `@align`                                                                              |

Each series yields `LabelList`, labels at its points or bars: `@position`, `@offset`,
`@dataKey`, `@formatter`, `@fontSize` and `@class`:

```gts
<c.Line @dataKey="desktop" as |line|>
  <line.LabelList @position="top" @offset={{12}} @class="fill-foreground" @fontSize={{12}} />
</c.Line>
```

A bar also yields `Cell`, one bar's attributes (`@fill`). Write it once per row, in the rows'
order. A bar also takes the `fill` in its row, as Recharts spreads the row over the bar. Its
labels take that fill, unless the list has a `@fill` (or a class that sets one).

A bar's `@shape` is a component that draws each bar, as Recharts' `shape` function does. It gets
`@props` (its rectangle, attributes and row) and `@index`. `Rectangle` is Recharts' rectangle,
for that component to use:

```gts
import { Rectangle, type BarShapeSignature } from '@ember-joinery/chart'

const isActive = (index: number) => index === 2

const BarShape: TOC<BarShapeSignature> = <template>
  {{#if (isActive @index)}}
    <Rectangle @props={{@props}} stroke={{@props.payload.fill}} stroke-dasharray="4" />
  {{else}}
    <Rectangle @props={{@props}} />
  {{/if}}
</template>
```

A series' `@dot` and `@activeDot` take `false`, attributes (`{ r: 6 }`), or a component. The
component gets `@cx`, `@cy`, `@r`, `@index`, `@value`, `@payload` (the row) and the series'
colours. `Dot` is Recharts' circle, for a component of your own:

```gts
import { Dot, type DotArgs } from '@ember-joinery/chart'

const ColoredDot: TOC<{ Args: DotArgs; Element: Element }> = <template>
  <Dot @cx={{@cx}} @cy={{@cy}} @r={{5}} fill={{@payload.fill}} />
</template>
```

### PieChart

Recharts' `PieChart`. It fills the container and follows its size, or draws at `@width` and
`@height`. It takes `@margin`, `@accessibilityLayer`, `@title` and `@desc` as the other charts
do. It also takes `@data`, for a pie with none of its own. It also takes the ring that positions
a `Label` (`@cx`, `@cy`, `@innerRadius`, `@outerRadius`, `@startAngle`, `@endAngle`). It yields
`Pie`, `ChartTooltip` and `ChartLegend`.

| `c.Pie` argument           | Type                   | Default     | What it does                                                     |
| -------------------------- | ---------------------- | ----------- | ---------------------------------------------------------------- |
| `@data`                    | `object[]`             | the chart's | The rows, a sector each                                          |
| `@dataKey`                 | `string`, a function   | `"value"`   | Each row's value                                                 |
| `@nameKey`                 | `string`, a function   | `"name"`    | Each row's name, for the tooltip and legend (else its index)     |
| `@innerRadius`             | `number`, `string`     | `0`         | The hole's radius, in pixels or a percentage of the largest      |
| `@outerRadius`             | `number`, `string`     | `"80%"`     | The pie's radius                                                 |
| `@cx`, `@cy`               | `number`, `string`     | `"50%"`     | The centre                                                       |
| `@startAngle`, `@endAngle` | `number`               | `0`, `360`  | The angles, counter-clockwise from 3 o'clock                     |
| `@paddingAngle`            | `number`               | `0`         | The gap between sectors, in degrees                              |
| `@fill`, `@stroke`         | `string`               | grey, white | A sector's fill where its row and `Cell` have none, and its edge |
| `@strokeWidth`             | `number`               |             | The edge's width                                                 |
| `@label`                   | `boolean`, a component | `false`     | A label past each sector, with a line to it                      |
| `@labelLine`               | `boolean`              | `true`      | Whether a label has a line to its sector                         |
| `@shape`                   | a component            | `Sector`    | Draws each sector                                                |

Each sector takes the `fill` in its row, as in Recharts. A pie yields `LabelList` (labels on its
sectors, in the middle of the ring by default; `@position="outside"`, `"center"`). It also yields
`Cell`, one sector's `@fill`, once per row.

It also yields `Label`, a label for the pie. The label takes a `@value`, or a `@content`
component that gets `@viewBox`. That view box is the chart's ring, with its centre at `cx` and
`cy`. The component draws inside the pie after its sectors:

```gts
import type { LabelContentSignature } from '@ember-joinery/chart'

const Total: TOC<LabelContentSignature> = <template>
  <text x={{@viewBox.cx}} y={{@viewBox.cy}} text-anchor="middle" dominant-baseline="middle">
    1,125
  </text>
</template>

<template>
  <c.Pie @data={{chartData}} @dataKey="visitors" @innerRadius={{60}} as |pie|>
    <pie.Label @content={{Total}} />
  </c.Pie>
</template>
```

A pie's `@label` component gets `@props`: the label's `x`, `y` and `textAnchor`, and the
sector, its row in `payload`. It also gets `@index`. The pie's `@shape` gets `@props` (the
sector's geometry, attributes and row) and `@index`. `Sector`, Recharts' sector, draws these
props (`<Sector @props={{@props}} @outerRadius={{…}} />`). Glimmer has no spread, so both take
the props whole, as upstream spreads `{...props}`.

The tooltip shows the sector under the pointer, beside its middle. The legend has an entry per
row. Their content is `ChartTooltipContent` and `ChartLegendContent`, as in the other charts. A
pie's tooltip entry gets its name from its row's `@nameKey`, so `nameKey` finds it in the
config. A `ChartLegend`'s `@class` reaches its content, as Recharts' `className` does.

### ChartTooltipContent

The tooltip's box. The chart gives it `@active`, `@payload`, `@label` and `@config`. It also
renders on its own, when you give it these.

| Argument          | Type                          | Default | What it does                                 |
| ----------------- | ----------------------------- | ------- | -------------------------------------------- |
| `@indicator`      | `"dot"`, `"line"`, `"dashed"` | `"dot"` | How each entry is marked                     |
| `@hideLabel`      | `boolean`                     | `false` | Hides the label                              |
| `@hideIndicator`  | `boolean`                     | `false` | Hides the indicators                         |
| `@labelKey`       | `string`                      |         | The config or data key of the label          |
| `@nameKey`        | `string`                      |         | The config or data key of each entry's name  |
| `@labelFormatter` | `(label, payload) => string`  |         | Formats the label                            |
| `@labelClassName` | `string`                      |         | Classes for the label                        |
| `@formatter`      | a function, or a component    |         | Formats each entry (see below)               |
| `@color`          | `string`                      |         | One indicator colour for every entry         |
| `@class`          | `string`                      |         | Classes for the box, in a curried `@content` |

`@formatter` draws an entry in place of its indicator, name and value. Recharts' `formatter`
returns text or markup. Here a function returns the text (`(value, name, item, index, payload)
=> string`). A component draws markup. It gets the same values as `@value`, `@name`, `@item`,
`@index` and `@payload` (the row), and the chart's `@config`. Either can also go on the
`ChartTooltip` part, which wins over its content's.

```gts
import type { TOC } from '@ember/component/template-only'
import { ChartTooltipContent, type TooltipFormatterSignature } from '@ember-joinery/chart'

const Kcal: TOC<TooltipFormatterSignature> = <template>
  {{@name}}
  <div class="ms-auto font-mono font-medium tabular-nums">
    {{@value}}
    <span class="font-normal text-muted-foreground">kcal</span>
  </div>
</template>

<template>
  <c.ChartTooltip @content={{component ChartTooltipContent hideLabel=true formatter=Kcal}} />
</template>
```

### ChartLegendContent

The legend. The chart gives it `@payload`, `@verticalAlign` and `@config`.

| Argument    | Type      | Default | What it does                                    |
| ----------- | --------- | ------- | ----------------------------------------------- |
| `@nameKey`  | `string`  |         | The config or data key of each entry's label    |
| `@hideIcon` | `boolean` | `false` | Shows a swatch even where the config has icon   |
| `@class`    | `string`  |         | Classes for the legend, in a curried `@content` |

`ChartStyle` writes the `--color-*` variables. `ChartContainer` renders it, so you need it only
for a chart outside one.

### Data attributes

| Element                           | Attribute                 | Value                                                  |
| --------------------------------- | ------------------------- | ------------------------------------------------------ |
| `ChartContainer`                  | `class`                   | `jn-chart`                                             |
|                                   | `data-slot`               | `chart`                                                |
|                                   | `data-chart`              | its id, which `ChartStyle`'s rules select              |
|                                   | `data-test-jn`            | `chart`                                                |
| the chart (`.recharts-wrapper`)   | `data-test-jn-part`       | `wrapper`                                              |
| its `<svg>` (`.recharts-surface`) | `data-test-jn-part`       | `surface`                                              |
| the plot area (its clip `<rect>`) | `data-test-jn-part`       | `plot`                                                 |
|                                   | `data-test-jn-categories` | where each row sits along the category axis, in pixels |
| a series                          | `data-test-jn-part`       | `series`, with `data-test-jn-value` its data key       |
|                                   | `data-test-jn-points`     | its points (a pie's sectors' middles), as `x,y` pairs  |
| a bar (`.recharts-rectangle`)     | `data-test-jn-part`       | `bar`, with `data-test-jn-value` its value             |
| a sector (`.recharts-sector`)     | `data-test-jn-part`       | `sector`, with `data-test-jn-value` its row's name     |
| `ChartTooltipContent`             | `data-test-jn`            | `chart-tooltip`                                        |
|                                   | `data-indicator`          | its `@indicator`                                       |
| `ChartLegendContent`              | `data-test-jn`            | `chart-legend`                                         |

What a chart draws carries Recharts' class names (`recharts-area-area`, `recharts-cartesian-grid`,
`recharts-tooltip-cursor`…), which the chart's CSS styles.

## Keyboard interactions

With the accessibility layer, the chart takes focus.

| Key                        | What it does                                                   |
| -------------------------- | -------------------------------------------------------------- |
| `Tab`                      | Focuses the chart, and shows the tooltip at the first row      |
| `ArrowRight` / `ArrowLeft` | Moves the tooltip to the next or previous row along the x-axis |
| `Enter`                    | Hides the tooltip, or shows it again                           |

When focus leaves the chart, the tooltip hides. On a reversed category axis (`@reversed`), the
arrows swap, so `ArrowRight` still moves right.

When the keyboard (or `@defaultIndex`) opens a tooltip, it points at the first series' point on
the row. Recharts' tooltip does the same. Recharts' bars give it no point. Thus in a bar chart,
it points at the row's tick, half way down the chart.

In a vertical chart (`@layout="vertical"`, its rows down the y-axis), `ArrowRight` moves to the
next row, down. `ArrowLeft` moves to the previous one, as in a horizontal chart. Recharts 3
moves the other way there. It flips every move in a chart that does not run left to right. Thus
its `ArrowRight` moves up a row.

In a pie chart, the tooltip shows a sector. `Tab` shows the first sector. `ArrowRight` and
`ArrowLeft` step to the next or previous one, through each pie in turn. Recharts 3 marks a
sector active from the keyboard, but shows no tooltip on a pie chart. Joinery's chart shows it.

## Testing

`ChartHarness` from `@ember-joinery/chart/test-support` drives a chart (`data-test-jn="chart"`).
It reads its series, axes, grid, labels and legend. It moves the tooltip as a user does.

```ts
import { ChartHarness } from '@ember-joinery/chart/test-support'

const chart = new ChartHarness('visitors') // <ChartContainer @name="visitors">
await chart.read('xTicks').should.eql(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'])
await chart.hover(1)
await chart.tooltip!.read('label').should.equal('February')
await chart.tooltip!.read('names').should.eql(['Desktop', 'Mobile'])
await chart.legend!.read('labels').should.eql(['Desktop', 'Mobile'])
```

| Member                 | What it is                                                                 |
| ---------------------- | -------------------------------------------------------------------------- |
| `width`, `height`      | The size the chart drew at                                                 |
| `plot`                 | The plot area: `{ x, y, width, height }`                                   |
| `color(key)`           | The chart's `--color-<key>`                                                |
| `series`               | Each series: `key`, `type`, `points`, `path`, `areaPath`, `fill`, `stroke` |
| `seriesFor(key)`       | One series, by data key                                                    |
| `bars(key)`            | A bar series' bars                                                         |
| `sectors(key)`         | A pie's sectors; `sectorNames(key)`, their rows' names                     |
| `isPie`                | Whether it is a pie chart                                                  |
| `dots(key)`            | A series' dots                                                             |
| `labels(key)`          | A series' labels' text (its first label list, or a pie's `@label`s)        |
| `labelLists(key)`      | Each of a series' label lists' text                                        |
| `labelLines(key)`      | The lines from a pie's sectors to their labels                             |
| `xTicks`, `yTicks`     | The axes' tick labels                                                      |
| `gridLines`            | `{ horizontal, vertical }`: where the grid's lines are                     |
| `categories`           | Where each row sits along the category axis                                |
| `hover(index, key?)`   | Points at row `index`, or at sector `index` of a pie (the first, or `key`) |
| `unhover()`            | Moves the pointer off the chart                                            |
| `focus()`, `blur()`    | Focuses the chart, or leaves it                                            |
| `press(key)`           | Presses `ArrowRight`, `ArrowLeft` or `Enter` on it                         |
| `isTooltipVisible`     | Whether the tooltip shows                                                  |
| `tooltip`              | The tooltip, a `ChartTooltipHarness`, while it shows                       |
| `tooltipPosition`      | Where the tooltip box is, against the chart                                |
| `cursor`, `activeDots` | The cursor and the active dots, while the tooltip shows                    |
| `legend`               | The legend, a `ChartLegendHarness`                                         |

`PolarChartHarness` is a `ChartHarness` for radar and radial bar charts. It also reads their
ring, grid, axes, polygons and bars (see [Radar Charts](/charts/radar.md#testing)).

`ChartTooltipHarness` reads a tooltip's `label`, `indicator`, `items` (each `key`, `name`,
`value` and `indicator`), `names` and `entryValues`. `ChartLegendHarness` reads a legend's `items`
and `labels`. Each example's Test tab has more.

## Upstream

shadcn/ui's [Chart](https://ui.shadcn.com/docs/components/radix/chart), from
`apps/v4/registry/bases/radix/ui/chart.tsx` at shadcn-ui/ui@8ab2771, in the Nova style, drawn
as Recharts 3.8 draws it.
