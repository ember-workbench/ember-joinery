import type { ChartConfig, LegendPayloadItem, TooltipPayloadItem } from '@ember-joinery/chart'

/** Visitors by month and device: the data most of shadcn's chart examples use. */
export const monthly = [
  { month: 'January', desktop: 186, mobile: 80 },
  { month: 'February', desktop: 305, mobile: 200 },
  { month: 'March', desktop: 237, mobile: 120 },
  { month: 'April', desktop: 73, mobile: 190 },
  { month: 'May', desktop: 209, mobile: 130 },
  { month: 'June', desktop: 214, mobile: 140 },
]

export const monthlyConfig = {
  desktop: { label: 'Desktop', color: 'var(--chart-1)' },
  mobile: { label: 'Mobile', color: 'var(--chart-2)' },
} satisfies ChartConfig

/** Visitors by browser, each row with its own fill. */
export const browsers = [
  { browser: 'chrome', visitors: 275, fill: 'var(--color-chrome)' },
  { browser: 'safari', visitors: 200, fill: 'var(--color-safari)' },
  { browser: 'firefox', visitors: 187, fill: 'var(--color-firefox)' },
  { browser: 'edge', visitors: 173, fill: 'var(--color-edge)' },
  { browser: 'other', visitors: 90, fill: 'var(--color-other)' },
]

export const monthAbbr = (value: string) => value.slice(0, 3)

/** What a chart hands its tooltip for January. */
export const tooltipPayload: TooltipPayloadItem[] = [
  { name: 'desktop', dataKey: 'desktop', value: 186, color: 'var(--chart-1)', payload: monthly[0] },
  { name: 'mobile', dataKey: 'mobile', value: 80, color: 'var(--chart-2)', payload: monthly[0] },
]

/** What a chart hands its legend. */
export const legendPayload: LegendPayloadItem[] = [
  { value: 'desktop', dataKey: 'desktop', color: 'var(--chart-1)' },
  { value: 'mobile', dataKey: 'mobile', color: 'var(--chart-2)' },
]
