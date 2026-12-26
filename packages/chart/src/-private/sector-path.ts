/*
 * What the pie, radar and radial bar charts share: points on a circle, a sector's path (recharts'
 * `Sector`, with or without rounded corners), and where a label sits against a sector (its polar
 * `Label`).
 *
 * recharts is MIT licensed; its notice is in NOTICE, and the build keeps it in the module that
 * ships this (see rollup.config.mjs).
 */
import { isString } from '@sindresorhus/is'

export const RADIAN = Math.PI / 180

/** A text's `dy` for its vertical anchor, on one line, as recharts' `Text` works it out. */
export const TEXT_DY = { start: '0.71em', middle: '0.355em', end: '0em' } as const

export interface CirclePoint {
  x: number
  y: number
}

/** A ring segment: its centre, radii and angles (degrees, counter-clockwise from 3 o'clock). */
export interface Ring {
  cx: number
  cy: number
  innerRadius: number
  outerRadius: number
  startAngle: number
  endAngle: number
}

/** A ring segment with rounded corners. */
export interface CornerRing extends Ring {
  cornerRadius: number
  forceCornerRadius: boolean
  cornerIsExternal: boolean
}

/** recharts' `polarToCartesian`: the point at `radius` and `angle` from the centre. */
export function polarToCartesian(
  cx: number,
  cy: number,
  radius: number,
  angle: number,
): CirclePoint {
  return {
    x: cx + Math.cos(-RADIAN * angle) * radius,
    y: cy + Math.sin(-RADIAN * angle) * radius,
  }
}

export function mathSign(value: number): number {
  if (value === 0) return 0
  return value > 0 ? 1 : -1
}

/** recharts' `round`: four decimals, and never `-0`. */
export function round4(value: number): number {
  const rounded = Math.round(value * 10000) / 10000
  return Object.is(rounded, -0) ? 0 : rounded
}

/** recharts' `roundTemplateLiteral`: a path with each number rounded to four decimals. */
export function path(strings: TemplateStringsArray, ...values: (number | string)[]): string {
  return strings.reduce((out, string, i) => {
    if (i === 0) return string
    const value = values[i - 1]
    return out + (isString(value) ? value : round4(value!)) + string
  }, '')
}

function plainPath({ cx, cy, innerRadius, outerRadius, startAngle, endAngle }: Ring): string {
  const size = Math.min(Math.abs(endAngle - startAngle), 359.999)
  const angle = mathSign(endAngle - startAngle) * size
  // When the angle is 360, the start and end points coincide.
  const tempEndAngle = startAngle + angle
  const isLarge = +(Math.abs(angle) > 180)
  const outerStart = polarToCartesian(cx, cy, outerRadius, startAngle)
  const outerEnd = polarToCartesian(cx, cy, outerRadius, tempEndAngle)
  const outer = path`M ${outerStart.x},${outerStart.y}
    A ${outerRadius},${outerRadius},0,
    ${isLarge},${+(startAngle > tempEndAngle)},
    ${outerEnd.x},${outerEnd.y}
  `
  if (!(innerRadius > 0)) return outer + path`L ${cx},${cy} Z`
  const innerStart = polarToCartesian(cx, cy, innerRadius, startAngle)
  const innerEnd = polarToCartesian(cx, cy, innerRadius, tempEndAngle)
  return (
    outer +
    path`L ${innerEnd.x},${innerEnd.y}
            A ${innerRadius},${innerRadius},0,
            ${isLarge},${+(startAngle <= tempEndAngle)},
            ${innerStart.x},${innerStart.y} Z`
  )
}

/** The circle that rounds a corner: where it touches the arc, and where the radius line. */
function tangentCircle(options: {
  ring: CornerRing
  radius: number
  angle: number
  sign: number
  isExternal: boolean
}) {
  const { ring, radius, angle, sign, isExternal } = options
  const { cx, cy, cornerRadius, cornerIsExternal } = ring
  const centerRadius = cornerRadius * (isExternal ? 1 : -1) + radius
  const theta = Math.asin(cornerRadius / centerRadius) / RADIAN
  const centerAngle = cornerIsExternal ? angle : angle + sign * theta
  const circleTangency = polarToCartesian(cx, cy, radius, centerAngle)
  const lineTangencyAngle = cornerIsExternal ? angle - sign * theta : angle
  const lineTangency = polarToCartesian(
    cx,
    cy,
    centerRadius * Math.cos(theta * RADIAN),
    lineTangencyAngle,
  )
  return { circleTangency, lineTangency, theta }
}

/** The corners at both ends of the ring's inner or outer arc, and the arc left between them. */
function arcCorners(ring: CornerRing, radius: number, isExternal: boolean) {
  const { startAngle, endAngle } = ring
  const sign = mathSign(endAngle - startAngle)
  const start = tangentCircle({ ring, radius, angle: startAngle, sign, isExternal })
  const end = tangentCircle({ ring, radius, angle: endAngle, sign: -sign, isExternal })
  const span = Math.abs(startAngle - endAngle)
  return { start, end, arc: ring.cornerIsExternal ? span : span - start.theta - end.theta }
}

/** The inner arc of a ring with rounded corners, back from its end to its start. */
function innerCornerPath(ring: CornerRing): string {
  const { cx, cy, innerRadius: inner, cornerRadius: corner, startAngle, endAngle } = ring
  if (!(inner > 0)) return path`L${cx},${cy}Z`
  const { start, end, arc } = arcCorners(ring, inner, true)
  if (arc < 0 && corner === 0) return `L${cx},${cy}Z`
  const sign = mathSign(endAngle - startAngle)
  const s = +(sign < 0)
  return path`L${end.lineTangency.x},${end.lineTangency.y}
      A${corner},${corner},0,0,${s},${end.circleTangency.x},${end.circleTangency.y}
      A${inner},${inner},0,${+(arc > 180)},${+(sign > 0)},${start.circleTangency.x},${start.circleTangency.y}
      A${corner},${corner},0,0,${s},${start.lineTangency.x},${start.lineTangency.y}Z`
}

function cornerPath(ring: CornerRing): string {
  const { outerRadius: outer, cornerRadius: corner, startAngle, endAngle } = ring
  const { start, end, arc } = arcCorners(ring, outer, false)
  if (arc < 0) {
    if (!ring.forceCornerRadius) return plainPath(ring)
    return path`M ${start.lineTangency.x},${start.lineTangency.y}
        a${corner},${corner},0,0,1,${corner * 2},0
        a${corner},${corner},0,0,1,${-corner * 2},0
      `
  }
  const s = +(mathSign(endAngle - startAngle) < 0)
  return (
    path`M ${start.lineTangency.x},${start.lineTangency.y}
    A${corner},${corner},0,0,${s},${start.circleTangency.x},${start.circleTangency.y}
    A${outer},${outer},0,${+(arc > 180)},${s},${end.circleTangency.x},${end.circleTangency.y}
    A${corner},${corner},0,0,${s},${end.lineTangency.x},${end.lineTangency.y}
  ` + innerCornerPath(ring)
  )
}

/**
 * recharts' `Sector` path: a ring segment from `startAngle` to `endAngle`, its corners rounded
 * where `cornerRadius` (given the ring's width) is more than 0. Null where recharts draws
 * nothing: an empty angle, or an outer radius inside the inner one.
 */
export function ringPath(
  ring: Ring & { forceCornerRadius?: boolean; cornerIsExternal?: boolean },
  cornerRadiusOf: (width: number) => number,
): string | null {
  const { innerRadius, outerRadius, startAngle, endAngle } = ring
  if (outerRadius < innerRadius || startAngle === endAngle) return null
  const width = outerRadius - innerRadius
  const cornerRadius = cornerRadiusOf(width)
  if (!(cornerRadius > 0 && Math.abs(startAngle - endAngle) < 360)) return plainPath(ring)
  return cornerPath({
    ...ring,
    cornerRadius: Math.min(cornerRadius, width / 2),
    forceCornerRadius: ring.forceCornerRadius ?? false,
    cornerIsExternal: ring.cornerIsExternal ?? false,
  })
}

/** Where a polar label sits against a sector (or the chart's ring), and how it is anchored. */
export interface PolarLabelAttrs {
  x: number
  y: number
  textAnchor: 'start' | 'middle' | 'end'
  dy: string
}

/** The `dy` of a label at the centre of the ring, by its position. */
const CENTER_DY = new Map<string | undefined, string>([
  ['center', TEXT_DY.middle],
  ['centerTop', TEXT_DY.start],
  ['centerBottom', TEXT_DY.end],
])

/** recharts' `getAttrsOfPolarLabel`: where a label sits against a sector, and how it is anchored. */
export function polarLabelOf(
  ring: Ring,
  offset: number,
  position: 'outside' | 'center' | 'centerTop' | 'centerBottom' | 'middle' | undefined,
): PolarLabelAttrs {
  const { cx, cy, innerRadius, outerRadius, startAngle, endAngle } = ring
  const centerDy = CENTER_DY.get(position)
  if (centerDy !== undefined) return { x: cx, y: cy, textAnchor: 'middle', dy: centerDy }
  const midAngle = (startAngle + endAngle) / 2
  if (position === 'outside') {
    const { x, y } = polarToCartesian(cx, cy, outerRadius + offset, midAngle)
    return { x, y, textAnchor: x >= cx ? 'start' : 'end', dy: TEXT_DY.middle }
  }
  const { x, y } = polarToCartesian(cx, cy, (innerRadius + outerRadius) / 2, midAngle)
  return { x, y, textAnchor: 'middle', dy: TEXT_DY.middle }
}

/**
 * recharts' `inRangeOfSector`: the radius and angle of a point from the ring's centre, the angle
 * in the ring's own turns, or null for a point outside the ring or its angles.
 */
export function pointOnRing(
  point: CirclePoint,
  ring: Ring,
): { radius: number; angle: number } | null {
  const radius = Math.sqrt((point.x - ring.cx) ** 2 + (point.y - ring.cy) ** 2)
  if (radius < ring.innerRadius || radius > ring.outerRadius || radius === 0) return null
  let radians = Math.acos((point.x - ring.cx) / radius)
  if (point.y > ring.cy) radians = 2 * Math.PI - radians
  const turns = Math.min(Math.floor(ring.startAngle / 360), Math.floor(ring.endAngle / 360)) * 360
  const angle = angleBetween(radians / RADIAN, ring.startAngle - turns, ring.endAngle - turns)
  return angle === null ? null : { radius, angle: angle + turns }
}

/** The angle, turned until it is between two others in either order, or null where it can't be. */
function angleBetween(angle: number, start: number, end: number): number | null {
  const low = start <= end ? start : end
  const high = start <= end ? end : start
  let turned = angle
  while (turned > high) turned -= 360
  while (turned < low) turned += 360
  return turned >= low && turned <= high ? turned : null
}

/** The number a value stands for: a percentage of `total`, or itself. */
function numberIn(value: number | string, total: number): number {
  if (!isString(value) || !value.includes('%')) return +value
  return (total * parseFloat(value.slice(0, value.indexOf('%')))) / 100
}

/**
 * recharts' `getPercentValue`: a percentage of `total` (`'80%'`), or a number as is. With
 * `validate`, never more than `total`. It multiplies before it divides, as recharts does, so the
 * radii come out as recharts' do to the last digit.
 */
export function percentIn(
  value: number | string,
  total: number,
  fallback: number,
  validate: boolean,
): number {
  const number = numberIn(value, total)
  const result = Number.isNaN(number) ? fallback : number
  return validate && result > total ? total : result
}
