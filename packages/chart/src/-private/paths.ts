/*
 * The SVG paths a chart draws: curves (d3-shape, as recharts' Curve draws them) and bars with
 * rounded corners (recharts' Rectangle).
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isNumber } from '@sindresorhus/is'
import {
  area as d3Area,
  curveBasis,
  curveBasisClosed,
  curveBasisOpen,
  curveBumpX,
  curveBumpY,
  curveLinear,
  curveLinearClosed,
  curveMonotoneX,
  curveMonotoneY,
  curveNatural,
  curveStep,
  curveStepAfter,
  curveStepBefore,
  line as d3Line,
  type CurveFactory,
} from 'd3-shape'

/**
 * How a line or area joins its points, as recharts' `type`: `natural`, `monotone`, `linear`,
 * `step` and the rest of d3-shape's curves.
 */
export type CurveType =
  | 'basis'
  | 'basisClosed'
  | 'basisOpen'
  | 'bump'
  | 'bumpX'
  | 'bumpY'
  | 'linear'
  | 'linearClosed'
  | 'monotone'
  | 'monotoneX'
  | 'monotoneY'
  | 'natural'
  | 'step'
  | 'stepAfter'
  | 'stepBefore'

const CURVES: Record<string, CurveFactory> = {
  basis: curveBasis,
  basisClosed: curveBasisClosed,
  basisOpen: curveBasisOpen,
  bumpX: curveBumpX,
  bumpY: curveBumpY,
  linear: curveLinear,
  linearClosed: curveLinearClosed,
  monotoneX: curveMonotoneX,
  monotoneY: curveMonotoneY,
  natural: curveNatural,
  step: curveStep,
  stepAfter: curveStepAfter,
  stepBefore: curveStepBefore,
}

/** The d3 curve for a type; `monotone` and `bump` follow the layout, as recharts' do. */
export function curveFactory(
  type: CurveType | undefined,
  layout: 'horizontal' | 'vertical',
): CurveFactory {
  if (type === 'monotone' || type === 'bump') {
    return CURVES[`${type}${layout === 'vertical' ? 'Y' : 'X'}`]!
  }
  return CURVES[type ?? 'linear'] ?? curveLinear
}

/** A point of a series; `null` coordinates leave a gap. */
export interface Point {
  x: number | null
  y: number | null
}

const defined = (p: Point) =>
  p.x !== null && p.y !== null && Number.isFinite(p.x) && Number.isFinite(p.y)

/** The path through `points`, skipping the gaps (or joining over them, with `connectNulls`). */
export function linePath(
  points: readonly Point[],
  type: CurveType | undefined,
  layout: 'horizontal' | 'vertical',
  connectNulls = false,
): string | null {
  const finalPoints = connectNulls ? points.filter(defined) : points
  return d3Line<Point>()
    .x(p => p.x!)
    .y(p => p.y!)
    .defined(defined)
    .curve(curveFactory(type, layout))(finalPoints)
}

/** An area's edge: its points, and how the curve joins them. */
interface AreaEdge {
  points: readonly Point[]
  curve: CurveFactory
  layout: 'horizontal' | 'vertical'
  connectNulls: boolean
}

/** The area down to a flat base. */
function flatAreaPath({ points, curve, layout, connectNulls }: AreaEdge, base: number) {
  const area = d3Area<Point>()
  const generator =
    layout === 'vertical'
      ? area
          .y(d => d.y!)
          .x1(d => d.x!)
          .x0(base)
      : area
          .x(d => d.x!)
          .y1(d => d.y!)
          .y0(base)
  return generator.defined(defined).curve(curve)(connectNulls ? points.filter(defined) : points)
}

/** The area down to a point for each of its points. */
function bandAreaPath(
  { points, curve, layout, connectNulls }: AreaEdge,
  base: readonly (Point | undefined)[],
) {
  const paired = points.map((point, index) => ({ ...point, base: base[index]! }))
  type Paired = (typeof paired)[number]
  const isDefined = (d: Paired) => d.base != null && defined(d.base) && defined(d)
  const area = d3Area<Paired>()
  const generator =
    layout === 'vertical'
      ? area
          .y(d => d.y!)
          .x1(d => d.x!)
          .x0(d => d.base.x!)
      : area
          .x(d => d.x!)
          .y1(d => d.y!)
          .y0(d => d.base.y!)
  return generator.defined(isDefined).curve(curve)(connectNulls ? paired.filter(isDefined) : paired)
}

/**
 * The area between `points` and a base: a number (a flat base, the axis's) or a point per
 * point (a stacked area's lower edge).
 */
export function areaPath(
  points: readonly Point[],
  base: number | readonly Point[],
  type: CurveType | undefined,
  layout: 'horizontal' | 'vertical',
  connectNulls = false,
): string | null {
  const edge: AreaEdge = { points, curve: curveFactory(type, layout), layout, connectNulls }
  return isNumberBase(base) ? flatAreaPath(edge, base) : bandAreaPath(edge, base)
}

const isNumberBase = (base: number | readonly Point[]): base is number => !Array.isArray(base)

/** A number with at most four decimals, as recharts writes a rectangle's path. */
function round(value: number): number {
  return Math.round(value * 10000) / 10000
}

function path(strings: TemplateStringsArray, ...values: number[]): string {
  return strings.reduce(
    (out, string, i) => out + string + (i < values.length ? round(values[i]!) : ''),
    '',
  )
}

/** A rectangle, with the direction it is drawn in: a negative size draws it the other way. */
interface Rectangle {
  x: number
  y: number
  width: number
  height: number
  xSign: number
  ySign: number
  /** The arcs' sweep flag. */
  clockWise: number
}

/** A rectangle with a radius for each corner, from the top left one round. */
function fourCornersPath(rectangle: Rectangle, radii: readonly number[]): string {
  const { x, y, width, height, xSign, ySign, clockWise } = rectangle
  const [topLeft, topRight, bottomRight, bottomLeft] = radii as [number, number, number, number]
  const right = x + width
  const bottom = y + height
  const arc = (r: number, space: string, toX: number, toY: number) =>
    r > 0 ? path`A ${r},${r},0,0,${clockWise},` + space + path`${toX},${toY}` : ''
  const newLine = '\n        '
  return [
    path`M${x},${y + ySign * topLeft}`,
    arc(topLeft, '', x + xSign * topLeft, y),
    path`L ${right - xSign * topRight},${y}`,
    arc(topRight, newLine, right, y + ySign * topRight),
    path`L ${right},${bottom - ySign * bottomRight}`,
    arc(bottomRight, newLine, right - xSign * bottomRight, bottom),
    path`L ${x + xSign * bottomLeft},${bottom}`,
    arc(bottomLeft, newLine, x, bottom - ySign * bottomLeft),
    'Z',
  ].join('')
}

/** A rectangle with one radius for its four corners. */
function roundedPath(rectangle: Rectangle, r: number): string {
  const { x, y, width, height, xSign, ySign, clockWise } = rectangle
  return path`M ${x},${y + ySign * r}
            A ${r},${r},0,0,${clockWise},${x + xSign * r},${y}
            L ${x + width - xSign * r},${y}
            A ${r},${r},0,0,${clockWise},${x + width},${y + ySign * r}
            L ${x + width},${y + height - ySign * r}
            A ${r},${r},0,0,${clockWise},${x + width - xSign * r},${y + height}
            L ${x + xSign * r},${y + height}
            A ${r},${r},0,0,${clockWise},${x},${y + height - ySign * r} Z`
}

const signOf = (size: number): number => (round(size) >= 0 ? 1 : -1)

/**
 * A rectangle's path, its corners rounded by `radius`: one number for all four, or
 * `[topLeft, topRight, bottomRight, bottomLeft]`. recharts' `getRectanglePath`.
 */
export function rectanglePath(
  x: number,
  y: number,
  width: number,
  height: number,
  radius: number | readonly number[] = 0,
): string {
  const maxRadius = Math.min(Math.abs(round(width)) / 2, Math.abs(round(height)) / 2)
  if (!(maxRadius > 0)) return path`M ${x},${y} h ${width} v ${height} h ${-width} Z`
  const xSign = signOf(width)
  const ySign = signOf(height)
  const clockWise = xSign === ySign ? 1 : 0
  const rectangle: Rectangle = { x, y, width, height, xSign, ySign, clockWise }
  if (Array.isArray(radius)) {
    const radii = [0, 1, 2, 3].map(i => Math.min((radius as number[])[i] ?? 0, maxRadius))
    return fourCornersPath(rectangle, radii)
  }
  return isNumber(radius) && radius > 0
    ? roundedPath(rectangle, Math.min(maxRadius, radius))
    : path`M ${x},${y} h ${width} v ${height} h ${-width} Z`
}
