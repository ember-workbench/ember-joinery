// The layout of @ember-joinery/chart, case by case: what each function of the geometry gives for
// inputs that reach each of its branches. The expected numbers are in
// fixtures/chart-geometry.json. To write them again after a change that is meant to move marks:
//
//   UPDATE=1 node --test scripts/chart-geometry.test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const src = process.env.CHART_SRC ?? join(here, '../packages/chart/src')
const load = file => import(pathToFileURL(resolve(src, '-private', file)).href)

// Text is measured in the page. Here each character is 7px wide, and a line is 14px high.
const span = { style: {}, setAttribute() {}, textContent: '' }
span.getBoundingClientRect = () => ({ width: span.textContent.length * 7, height: 14 })
globalThis.document = {
  getElementById: () => span,
  createElement: () => span,
  body: { appendChild() {} },
}

const cartesian = await load('cartesian.ts')
const polar = await load('polar-geometry.ts')
const pie = await load('polar.ts')
const paths = await load('paths.ts')
const ticks = await load('tick-interval.ts')
const nice = await load('nice-ticks.ts')

const rows = [
  { month: 'January', a: 186, b: 80, neg: -40, range: [10, 90], num: 1 },
  { month: 'February', a: 305, b: 200, neg: 60, range: [30, 120], num: 2 },
  { month: 'March', a: null, b: 120, neg: 0, range: [50, 'x'], num: 4 },
  { month: 'April', a: 73, b: '', neg: -90, range: [5, 60], num: 8 },
  { month: 'May', a: 209, b: 130, neg: 25, range: [80, 100], num: 'x' },
]
const x = settings => ({ ...cartesian.defaultAxis('x', false), dataKey: 'month', ...settings })
const y = settings => ({ ...cartesian.defaultAxis('y', false), ...settings })
const series = (type, dataKey, settings) => ({
  id: `${type}-${String(dataKey)}`,
  type,
  dataKey,
  hide: false,
  ...settings,
})
const chart = input => ({
  chartName: 'BarChart',
  layout: 'horizontal',
  width: 400,
  height: 200,
  margin: { top: 5, right: 5, bottom: 5, left: 5 },
  data: rows,
  xAxis: x(),
  yAxis: y(),
  series: [series('bar', 'a')],
  stackOffset: 'none',
  barCategoryGap: '10%',
  barGap: 4,
  tickStyle: { x: {}, y: {} },
  measure: true,
  ...input,
})
const legend = settings => ({
  width: 100,
  height: 20,
  verticalAlign: 'bottom',
  align: 'center',
  layout: 'horizontal',
  ...settings,
})
const stacked = [
  series('bar', 'a', { stackId: 's' }),
  series('bar', 'neg', { stackId: 's' }),
  series('bar', 'b'),
]
const vertical = {
  layout: 'vertical',
  xAxis: x({ type: 'number', dataKey: undefined }),
  yAxis: y({ type: 'category', dataKey: 'month' }),
}

const CARTESIAN = {
  'one bar series': {},
  'no rows': { data: [] },
  'no text measurement': { measure: false },
  'no text measurement, every second tick': { measure: false, xAxis: x({ interval: 1 }) },
  'two series side by side': { series: [series('bar', 'a'), series('bar', 'b')] },
  'a hidden series': { series: [series('bar', 'a', { hide: true }), series('bar', 'b')] },
  'a bar with a shape of its own': { series: [series('bar', 'neg', { hasCustomShape: true })] },
  'range bars': { series: [series('bar', 'range')] },
  'bars with a size': {
    series: [series('bar', 'a', { barSize: 10 }), series('bar', 'b', { barSize: 20 })],
  },
  'bars whose sizes fill the band': {
    series: [series('bar', 'a', { barSize: 50 }), series('bar', 'b', { barSize: 50 })],
  },
  'bars whose sizes with their gap fill the band': {
    barGap: 30,
    series: [series('bar', 'a', { barSize: 30 }), series('bar', 'b', { barSize: 30 })],
  },
  'bars with a gap wider than the band': {
    barGap: 100,
    series: [series('bar', 'a'), series('bar', 'b')],
  },
  'bars with a greatest size': { maxBarSize: 12 },
  "a bar's own greatest size": {
    maxBarSize: 12,
    series: [series('bar', 'a', { maxBarSize: 6 }), series('bar', 'b')],
  },
  'thin bars': { width: 80, series: [series('bar', 'a'), series('bar', 'b')] },
  'stacked bars': { series: stacked },
  'stacked bars, by sign': { series: stacked, stackOffset: 'sign' },
  'stacked bars, positive': { series: stacked, stackOffset: 'positive' },
  'stacked bars, expanded': { series: stacked, stackOffset: 'expand' },
  'stacked bars, silhouette': { series: stacked, stackOffset: 'silhouette' },
  'vertical bars': vertical,
  'vertical bars on a mirrored right axis': {
    ...vertical,
    yAxis: y({ type: 'category', dataKey: 'month', orientation: 'right', mirror: true }),
  },
  'vertical area': {
    ...vertical,
    chartName: 'AreaChart',
    series: [series('area', 'a'), series('area', 'range')],
  },
  'lines on points': { chartName: 'LineChart', series: [series('line', 'a'), series('line', 'b')] },
  'areas, stacked and a range': {
    chartName: 'AreaChart',
    series: [
      series('area', 'a', { stackId: 1 }),
      series('area', 'b', { stackId: 1 }),
      series('area', 'range'),
      series('area', 'neg', { baseValue: 'dataMin' }),
      series('area', 'neg', { id: 'max', baseValue: 'dataMax' }),
      series('area', 'neg', { id: 'fixed', baseValue: 20 }),
    ],
  },
  'a composed chart with no bar': { chartName: 'ComposedChart', series: [series('line', 'a')] },
  'a composed chart with a bar': {
    chartName: 'ComposedChart',
    series: [series('line', 'a'), series('bar', 'b')],
  },
  'a number axis for the categories': {
    chartName: 'LineChart',
    xAxis: x({ type: 'number', dataKey: 'num' }),
    series: [series('line', 'a')],
  },
  'reversed axes on the other sides': {
    xAxis: x({ reversed: true, orientation: 'top' }),
    yAxis: y({ reversed: true, orientation: 'right' }),
  },
  'mirrored axes': {
    xAxis: x({ mirror: true }),
    yAxis: y({ mirror: true }),
  },
  'a mirrored axis at the top': { xAxis: x({ mirror: true, orientation: 'top' }) },
  'hidden axes with padding': {
    xAxis: x({ hide: true, padding: { start: 10, end: 20 } }),
    yAxis: y({ hide: true, padding: { start: 3, end: 7 } }),
  },
  'ticks of the caller': {
    xAxis: x({ ticks: ['February', 'nowhere', 'May'] }),
    yAxis: y({ ticks: [0, 100, 400], unit: 'px', tickFormatter: v => (v ? `${v}!` : undefined) }),
  },
  'a band scale by name': { chartName: 'LineChart', xAxis: x({ scale: 'band' }) },
  'a domain of numbers': { yAxis: y({ domain: [0, 200] }) },
  'a domain that cuts the data off': { yAxis: y({ domain: [100, 200], allowDataOverflow: true }) },
  'a domain by the data': { yAxis: y({ domain: ['dataMin - 10', 'dataMax + 12.5'] }) },
  'a domain by the data, bare': { yAxis: y({ domain: ['dataMin', 'dataMax'] }) },
  'a domain of a function and a word': { yAxis: y({ domain: [min => min - 5, 'nothing'] }) },
  'only negative values': { data: rows.map(row => ({ ...row, a: -5 - Number(row.b) })) },
  'every third tick': { xAxis: x({ interval: 2 }) },
  'long labels, from the start': { width: 220, xAxis: x({ interval: 'preserveStart' }) },
  'long labels, from both ends': { width: 220, xAxis: x({ interval: 'preserveStartEnd' }) },
  'long labels, from the end': { width: 220 },
  'long labels, equidistant': { width: 220, xAxis: x({ interval: 'equidistantPreserveStart' }) },
  'long labels, equidistant to the end': {
    width: 220,
    xAxis: x({ interval: 'equidistantPreserveEnd' }),
  },
  'long labels at an angle': { width: 220, xAxis: x({ angle: 45, unit: '.' }) },
  'long labels flat on their side': { width: 220, xAxis: x({ angle: 180 }) },
  'long labels, almost flat': { width: 220, xAxis: x({ angle: 5 }) },
  'no tick labels': { xAxis: x({ tick: false }) },
  'a legend below': { legend: legend() },
  'a legend above': { legend: legend({ verticalAlign: 'top', align: 'left' }) },
  'a legend at the right, middle': { legend: legend({ verticalAlign: 'middle', align: 'right' }) },
  'a vertical legend at the left': { legend: legend({ layout: 'vertical', align: 'left' }) },
  'a vertical legend at the centre': { legend: legend({ layout: 'vertical' }) },
  'a legend in the middle': { legend: legend({ verticalAlign: 'middle' }) },
}

const polarRows = [
  { name: 'chrome', v: 275, w: 100, range: [50, 200], fill: 'a' },
  { name: 'safari', v: 200, w: 40, range: [20, 100], fill: 'b' },
  { name: 'other', v: 90, w: null, range: 30, fill: 'c' },
  { name: 'safari', v: -10, w: 70, range: [0, 60] },
]
const angle = settings => ({ ...polar.defaultAngleAxis(), ...settings })
const radius = settings => ({ ...polar.defaultRadiusAxis(), ...settings })
const bar = (dataKey, settings) => ({
  id: `bar-${dataKey}`,
  dataKey,
  hide: false,
  minPointSize: 0,
  ...settings,
})
const radar = (dataKey, settings) => ({ id: `radar-${dataKey}`, dataKey, hide: false, ...settings })
const ring = input => ({
  chartName: 'RadarChart',
  layout: 'centric',
  width: 300,
  height: 250,
  margin: { top: 5, right: 5, bottom: 5, left: 5 },
  cx: '50%',
  cy: '50%',
  innerRadius: 0,
  outerRadius: '80%',
  startAngle: 90,
  endAngle: -270,
  data: polarRows,
  angleAxis: angle({ dataKey: 'name' }),
  radiusAxis: radius(),
  radars: [],
  radialBars: [],
  stackOffset: 'none',
  barGap: 4,
  barCategoryGap: '10%',
  ...input,
})
const radial = input =>
  ring({
    chartName: 'RadialBarChart',
    layout: 'radial',
    startAngle: 0,
    endAngle: 360,
    innerRadius: 30,
    outerRadius: 110,
    angleAxis: angle(),
    radialBars: [bar('v')],
    ...input,
  })
const POLAR = {
  'a radar': ring({ radars: [radar('v'), radar('w', { hide: true })] }),
  'a range radar': ring({ radars: [radar('range')] }),
  'a radar with no axis key': ring({ angleAxis: angle(), radars: [radar('v')] }),
  'a radar with a number angle axis': ring({
    angleAxis: angle({ dataKey: 'v', type: 'number', tickCount: 4 }),
    radars: [radar('w')],
  }),
  'a radar over a fixed domain': ring({
    radiusAxis: radius({ domain: [0, 300] }),
    radars: [radar('v')],
  }),
  'a radar over a domain by the data': ring({
    radiusAxis: radius({ domain: ['dataMin - 10', 'dataMax + 20'] }),
    radars: [radar('v')],
  }),
  'a radar over a domain of functions': ring({
    radiusAxis: radius({
      domain: [
        () => {
          throw new Error('no')
        },
        max => max * 2,
      ],
    }),
    radars: [radar('v')],
  }),
  'a radar whose domain cuts the data off': ring({
    radiusAxis: radius({ domain: [50, 150], allowDataOverflow: true, reversed: true }),
    radars: [radar('v')],
  }),
  'a radar with ticks of the caller': ring({
    angleAxis: angle({ dataKey: 'name', ticks: ['chrome', 'other', 'nowhere'] }),
    radiusAxis: radius({ ticks: [0, 100, 300] }),
    radars: [radar('v')],
  }),
  'a radar on points': ring({
    angleAxis: angle({ dataKey: 'name', scale: 'point' }),
    radars: [radar('v')],
  }),
  'an empty radar': ring({ data: [], radars: [radar('v')] }),
  'an expanded radar': ring({ stackOffset: 'expand', radars: [radar('v')] }),
  'radial bars': radial(),
  'radial bars with a legend and a hidden bar': radial({
    legend: legend(),
    radialBars: [bar('v', { hide: true }), bar('w')],
  }),
  'radial bars by name, with a name twice': radial({
    radiusAxis: radius({ dataKey: 'name', type: 'category' }),
  }),
  'radial bars by name, each name once': radial({
    radiusAxis: radius({ dataKey: 'name', type: 'category', allowDuplicatedCategory: false }),
  }),
  'radial bars on a scale by name': radial({
    radiusAxis: radius({ dataKey: 'name', type: 'category', scale: 'band' }),
  }),
  'radial bars on a number axis': radial({ radiusAxis: radius({ dataKey: 'w', type: 'number' }) }),
  'radial bars from range values': radial({ radialBars: [bar('range')] }),
  'radial bars with a least size': radial({ radialBars: [bar('v', { minPointSize: 40 })] }),
  'radial bars with sizes': radial({
    radialBars: [bar('v', { barSize: 5 }), bar('w', { barSize: 8, maxBarSize: 3 })],
  }),
  'radial bars whose sizes fill the band': radial({
    radialBars: [bar('v', { barSize: 50 }), bar('w', { barSize: 50 })],
  }),
  'stacked radial bars': radial({
    radialBars: [bar('v', { stackId: 1 }), bar('w', { stackId: 1 }), bar('range')],
  }),
  'stacked radial bars, by sign': radial({
    stackOffset: 'sign',
    radialBars: [bar('v', { stackId: 1 }), bar('w', { stackId: 1 })],
  }),
  'stacked radial bars, positive': radial({
    stackOffset: 'positive',
    radialBars: [bar('v', { stackId: 1 }), bar('w', { stackId: 1 })],
  }),
  'stacked radial bars, cut by the domain': radial({
    angleAxis: angle({ type: 'number', domain: [20, 150], allowDataOverflow: true }),
    radialBars: [bar('v', { stackId: 1 }), bar('w', { stackId: 1 })],
  }),
  'bars around a ring': ring({ radialBars: [bar('v', { minPointSize: 10 }), bar('w')] }),
  'bars around a ring of negative values': ring({
    data: [{ v: -5 }, { v: -20 }],
    radiusAxis: radius({ domain: ['dataMin', 'dataMax'] }),
    radialBars: [bar('v')],
  }),
}

const pieSettings = settings => ({ ...pie.PIE_DEFAULTS, dataKey: 'v', ...settings })
const box = { top: 5, left: 5, width: 200, height: 180 }
const PIES = {
  'a pie': [pieSettings(), polarRows.slice(0, 3), []],
  'a donut with gaps, from the top': [
    pieSettings({ innerRadius: '50%', paddingAngle: 5, startAngle: 90, endAngle: -270 }),
    [...polarRows.slice(0, 2), { name: 'none', v: 0 }, { name: 'text', v: 'x' }],
    [{ fill: 'cell' }],
  ],
  'half a pie with a least angle': [
    pieSettings({ endAngle: 180, minAngle: 20, paddingAngle: 2, outerRadius: 60, maxRadius: 70 }),
    [{ v: 1 }, { v: 100 }],
    [],
  ],
  'a radius for each row': [
    pieSettings({ outerRadius: row => row.w ?? 'x', nameKey: 'none', cx: 10, cy: undefined }),
    polarRows.slice(0, 3),
    [],
  ],
  'nothing to share': [pieSettings(), [{ v: 0 }], []],
}

const SECTOR = {
  cx: 100,
  cy: 100,
  innerRadius: 40,
  outerRadius: 80,
  startAngle: 10,
  endAngle: 100,
}
const SECTORS = {
  'a ring segment': SECTOR,
  'a slice': { ...SECTOR, innerRadius: 0 },
  'the other way round': { ...SECTOR, startAngle: 300, endAngle: 20 },
  'a full circle': { ...SECTOR, startAngle: 0, endAngle: 360 },
  'no angle': { ...SECTOR, endAngle: 10 },
  'inside out': { ...SECTOR, outerRadius: 20 },
  'round corners': { ...SECTOR, cornerRadius: 10 },
  'round corners, the other way round': {
    ...SECTOR,
    startAngle: 300,
    endAngle: 20,
    cornerRadius: 10,
  },
  'round corners of a slice': { ...SECTOR, innerRadius: 0, cornerRadius: '10%' },
  'round corners outside': { ...SECTOR, cornerRadius: 10, cornerIsExternal: true },
  'corners too round': { ...SECTOR, endAngle: 14, cornerRadius: 20 },
  'corners too round, by force': {
    ...SECTOR,
    endAngle: 14,
    cornerRadius: 20,
    forceCornerRadius: true,
  },
}

const POINTS = [
  { x: 0, y: 10 },
  { x: 10, y: null },
  { x: 20, y: 30 },
  { x: 30, y: 5 },
  { x: 40, y: 25 },
]
const BASE = [{ x: 0, y: 40 }, { x: 10, y: 40 }, undefined, { x: 30, y: 45 }, { x: 40, y: 50 }]
const AROUND = Array.from({ length: 25 }, (_, i) => ({
  x: 150 + 60 * Math.cos(i),
  y: 125 + 60 * Math.sin(i),
}))
const tickAt = (coordinate, index) => ({ coordinate, index, value: index, offset: 0 })
const TICKS = [90, 0, -90, -180].map(tickAt)
const HALF = [30, 60, 90, 120].map(tickAt)

const numbers = object => Object.values(object)
const without = (object, ...keys) =>
  Object.fromEntries(Object.entries(object).filter(([key]) => !keys.includes(key)))
const drawnTicks = list =>
  list.map(t => [t.text, t.coordinate, ...numbers(t.line), ...numbers(t.label)])
const polarTicks = list => list.map(t => [t.index, t.coordinate, t.value, t.offset])

function cartesianResult(input) {
  const geometry = cartesian.cartesianGeometry(chart(input))
  const axis = drawn => ({
    ...without(drawn, 'settings'),
    box: numbers(drawn.box),
    line: numbers(drawn.line),
    ticks: drawnTicks(drawn.ticks),
  })
  return {
    ...geometry,
    categoryTicks: geometry.categoryTicks.map(numbers),
    series: geometry.series.map(({ settings, points, base, bars }) => ({
      id: settings.id,
      points: points.map(p => [p.x, p.y]),
      base: Array.isArray(base) ? base.map(p => [p.x, p.y]) : base,
      bars: bars.map(b => [b.index, b.x, b.y, b.width, b.height]),
      background: bars[0] && numbers(bars[0].background),
    })),
    xAxis: axis(geometry.xAxis),
    yAxis: axis(geometry.yAxis),
  }
}

function polarResult(input) {
  const geometry = polar.polarGeometry(input)
  const axis = drawn => ({
    ...without(drawn, 'settings', 'scale'),
    ticks: polarTicks(drawn.ticks),
    itemTicks: polarTicks(drawn.itemTicks),
    tooltipTicks: polarTicks(drawn.tooltipTicks),
  })
  return {
    ...geometry,
    angleAxis: axis(geometry.angleAxis),
    radiusAxis: axis(geometry.radiusAxis),
    angleAxisTicks: geometry.angleAxisTicks.map(tick => tick.index),
    tooltipAxis: geometry.tooltipAxis.axisType,
    tooltipTicks: geometry.tooltipTicks.length,
    radars: geometry.radars.map(r => [
      r.isRange,
      r.points.map(p => [p.x, p.y, p.name]),
      r.baseLinePoints.map(p => [p.x, p.y]),
    ]),
    radialBars: geometry.radialBars.map(b =>
      b.sectors.map(sector => [
        ...numbers(without(sector, 'payload', 'background')),
        sector.background && numbers(sector.background),
      ]),
    ),
  }
}

function pieResult([settings, data, cells]) {
  const sectors = pie.pieSectors(settings, data, cells, box)
  if (!sectors) return null
  return {
    sectors: sectors.map(sector => numbers(without(sector, 'payload'))),
    drawn: pie.drawnSectorAngles(sectors),
    labels: sectors.map(sector => pie.pieLabelPlacement(sector)),
    inside: AROUND.map(point => sectors.findIndex(sector => pie.inSector(point, sector))),
  }
}

/** Every case, by name: what the functions give for it. */
function results() {
  const each = (cases, run) =>
    Object.fromEntries(Object.entries(cases).map(([name, input]) => [name, run(input)]))
  return {
    cartesian: each(CARTESIAN, cartesianResult),
    polar: each(POLAR, polarResult),
    pies: each(PIES, pieResult),
    sectors: each(SECTORS, sector => [pie.sectorD(sector), polar.sectorPath(sector)]),
    labels: ['outside', 'center', 'centerTop', 'centerBottom', 'middle', undefined].map(
      position => [
        pie.polarLabelPlacement(SECTOR, 5, position),
        polar.polarLabelAttrs({ ...SECTOR, startAngle: 100, endAngle: 200 }, 5, position),
      ],
    ),
    arcs: ['insideStart', 'insideEnd', 'end'].flatMap(position => [
      polar.radialLabelPath(SECTOR, position, 5),
      polar.radialLabelPath({ ...SECTOR, endAngle: -40, clockWise: true }, position, 5),
    ]),
    paths: {
      lines: ['natural', 'monotone', 'bump', 'step', undefined, 'none'].map(type => [
        paths.linePath(POINTS, type, 'horizontal'),
        paths.linePath(POINTS, type, 'vertical', true),
      ]),
      areas: ['horizontal', 'vertical'].flatMap(layout => [
        paths.areaPath(POINTS, 50, 'linear', layout),
        paths.areaPath(POINTS, 50, 'linear', layout, true),
        paths.areaPath(POINTS, BASE, 'linear', layout),
        paths.areaPath(POINTS, BASE, 'linear', layout, true),
      ]),
      rectangles: [
        [0, 0, 10, 20],
        [5, 5, 10, 20, 3],
        [5, 5, -10, 20, 3],
        [5, 5, 10, -20, 30],
        [5, 5, 10, 20, [4, 0, 2, 9]],
        [5, 5, -10, -20, [0, 4]],
        [5, 5, 10, 20, [0, 0, 0, 0]],
        [5, 5, 0, 20, 4],
        [5, 5, 10, 20, -4],
      ].map(args => paths.rectanglePath(...args)),
      polygons: [
        polar.polygonPath([]),
        polar.polygonPath(POINTS),
        polar.polygonPath(POINTS, true),
        polar.polygonPath([{ x: null, y: 1 }, ...POINTS]),
        polar.rangePolygonPath(POINTS.slice(2), [...POINTS.slice(2)].reverse()),
        polar.gridPolygonPath(20, 50, 50, [0, 90, 180]),
      ],
    },
    pointer: {
      ring: AROUND.map(point =>
        polar.inRangeOfSector(point, {
          cx: 150,
          cy: 125,
          innerRadius: 20,
          outerRadius: 90,
          startAngle: point.x > 150 ? 90 : 400,
          endAngle: point.x > 150 ? -200 : 720,
        }),
      ),
      ticks: Array.from({ length: 40 }, (_, i) => [
        polar.activeTickIndex(i * 10 - 280, TICKS, 'angleAxis', [90, -270]),
        polar.activeTickIndex(i * 10 - 20, [0, 90, 180, 270].map(tickAt), 'angleAxis', [0, 360]),
        polar.activeTickIndex(i * 5, HALF, 'angleAxis', [0, 180]),
        polar.activeTickIndex(i * 5, HALF, 'radiusAxis', [0, 180]),
      ]),
      single: polar.activeTickIndex(5, [tickAt(1, 0)], 'radiusAxis', [0, 1]),
    },
    tooltip: [
      { coordinate: 50, reverse: false },
      { coordinate: 180, reverse: false },
      { coordinate: 5, reverse: true },
      { coordinate: 150, reverse: true },
      { coordinate: 50, reverse: true, allowEscape: true },
      { coordinate: 50, reverse: false, allowEscape: true },
      { coordinate: 50, reverse: false, position: 12 },
    ].map(options =>
      cartesian.tooltipTranslate({
        offset: 10,
        tooltipSize: 40,
        viewBoxStart: 5,
        viewBoxSize: 190,
        allowEscape: false,
        ...options,
      }),
    ),
    nice: [
      [[0, 305], 5],
      [[305, 0], 5],
      [[-50, 70], 5],
      [[-90, -20], 5],
      [[3, 3], 5],
      [[0, 0], 5],
      [[0.25, 0.25], 4],
      [[2.5, 2.5], 4],
      [[2.5, 2.5], 4, false],
      [[1, 2], 6, false],
      [[0, Infinity], 4],
      [[-Infinity, 0], 4],
      [[Infinity, 0], 4],
      [[0.01, 0.02], 1],
    ].flatMap(args => [
      nice.getNiceTickValues(...args).map(String),
      nice.getTickValuesFixedDomain(...args).map(String),
    ]),
    noTicks: ticks.visibleTicks({ ticks: [], tick: true }),
    percent: [
      polar.percentValue('150%', 80, 0, true),
      polar.percentValue('x', 80, 7),
      polar.percentValue(undefined, 80, 7),
      pie.percentOf('150%', 80, 0, true),
      pie.percentOf('x', 80, 7),
      pie.percentOf(undefined, 80, 7),
      cartesian.percentValue('x%', 80, 7),
      cartesian.percentValue('12', 80, 7),
      cartesian.percentValue('x', 80, 7),
    ],
  }
}

/** Numbers to 2 decimals: enough for a mark, and the same on each machine. */
const rounded = value =>
  JSON.parse(
    JSON.stringify(value, (_, v) =>
      typeof v === 'number' && Number.isFinite(v) ? Math.round(v * 100) / 100 || 0 : v,
    ),
  )

const fixture = join(here, 'fixtures/chart-geometry.json')
const actual = rounded(results())
if (process.env.UPDATE) {
  // A line for each case, so a change shows which cases it moves.
  const lines = ([group, cases]) =>
    Array.isArray(cases)
      ? `${JSON.stringify(group)}: ${JSON.stringify(cases)}`
      : `${JSON.stringify(group)}: {\n${Object.entries(cases)
          .map(([name, value]) => `${JSON.stringify(name)}: ${JSON.stringify(value)}`)
          .join(',\n')}\n}`
  writeFileSync(fixture, `{\n${Object.entries(actual).map(lines).join(',\n')}\n}\n`)
}
const expected = JSON.parse(readFileSync(fixture, 'utf8'))

for (const [group, cases] of Object.entries(expected)) {
  test(`chart geometry: ${group}`, async t => {
    if (Array.isArray(cases)) return assert.deepEqual(actual[group], cases)
    for (const [name, wanted] of Object.entries(cases)) {
      await t.test(name, () => assert.deepEqual(actual[group][name], wanted))
    }
  })
}

test('chart geometry: every case has an expected result', () => {
  assert.deepEqual(Object.keys(actual), Object.keys(expected))
  for (const group of ['cartesian', 'polar', 'pies', 'sectors']) {
    assert.deepEqual(Object.keys(actual[group]), Object.keys(expected[group]))
  }
})
